import { normalize, type Variant } from '@mpi-informatique/exercices-core';
import { filterAliases, filterFields, type SearchFilters } from './filters.ts';

export interface SearchState {
  query: string;
  filters: SearchFilters;
  code?: boolean;
}

export const base = (import.meta.env?.BASE_URL ?? '').replace(/\/$/, '');
export const assetUrl = (path: string): string => `${base}/${path.split('/').map(encodeURIComponent).join('/')}`;

export function searchQueryString(variant: Variant = 'enonce', state?: Partial<SearchState>): string {
  const parts: string[] = [];
  if (variant !== 'enonce') parts.push(`vue=${encodeURIComponent(variant)}`);
  const q = state?.query?.trim();
  if (q) parts.push(`q=${encodeURIComponent(q)}`);
  const filters = state?.filters;
  if (filters) {
    for (const key of filterFields) {
      const vals = filters[key];
      if (vals?.length) parts.push(`${key}=${vals.map(encodeURIComponent).join(',')}`);
    }
    if (filters.concoursAnnees) parts.push(`periode=${filters.concoursAnnees[0]}-${filters.concoursAnnees[1]}`);
  }
  if (state?.code === false) parts.push('code=0');
  return parts.length ? `?${parts.join('&')}` : '';
}

export const exerciseUrl = (id: string, variant: Variant = 'enonce', state?: Partial<SearchState>): string => {
  const qs = searchQueryString(variant, state);
  return id.startsWith('private:')
    ? `${base}/${qs}#${encodeURIComponent(id)}`
    : `${base}/${encodeURIComponent(id)}/${qs}`;
};

export const filterUrl = (state?: Partial<SearchState>): string => `${base}/${searchQueryString('enonce', state)}`;

export function routeId(pathname: string, hash = ''): string | undefined {
  if (hash.startsWith('#private%3A')) return decodeURIComponent(hash.slice(1));
  const match = pathname.slice(base.length).match(/^\/([^/]+)\/?$/);
  return match ? decodeURIComponent(match[1]!) : undefined;
}

export function routeVariant(search: string): Variant {
  const value = new URLSearchParams(search).get('vue');
  return value === 'corrige' || value === 'presentation' || value === 'competences' ? value : 'enonce';
}

export function routeCode(search: string): boolean | undefined {
  const value = new URLSearchParams(search).get('code');
  if (value === '0' || value === 'false') return false;
  if (value === '1' || value === 'true') return true;
  return undefined;
}

export function routeSearch(search: string): SearchState {
  const params = new URLSearchParams(search);
  const query = params.get('q')?.trim() ?? '';
  const filters: SearchFilters = {};
  for (const [rawKey, rawVal] of params.entries()) {
    const norm = normalize(rawKey);
    if (norm === 'periode') {
      const m = rawVal.match(/^(\d{4})-(\d{4})$/);
      if (m) {
        const from = Number(m[1]), to = Number(m[2]);
        if (from <= to) filters.concoursAnnees = [from, to];
      }
      continue;
    }
    if (!Object.hasOwn(filterAliases, norm)) continue;
    const key = filterAliases[norm]!;
    let vals = rawVal.split(',').map(v => v.trim()).filter(Boolean);
    if (key === 'difficulte') vals = vals.filter(v => /^[1-5]$/.test(v));
    if (vals.length) filters[key] = [...new Set([...(filters[key] ?? []), ...vals])];
  }
  return { query, filters };
}
