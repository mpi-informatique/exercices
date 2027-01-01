import { typeLabel, type Resource } from '@mpi-informatique/exercices-core';

export interface Badge { label: string; type: string }

// Distinguer un sujet complet de l'exercice extrait, même lorsque leurs titres sont identiques.
export const resourceTypeLabel = (resource: Resource): string => resource.type === 'concours' && resource.kind === 'document' ? 'Sujet' : typeLabel(resource.type);

export function contestLabel(contest: Resource['concours']): string {
  if (!contest) return '';
  const filiere = contest.filiere && contest.filiere.toUpperCase() !== 'MPI' ? contest.filiere : undefined;
  return [contest.nom, contest.oral ? undefined : contest.annee, filiere, contest.oral ? 'oral' : undefined]
    .filter(v => v !== undefined && v !== '').join(' ');
}

export function resourceBadges(resource: Resource): Badge[] {
  const contest = contestLabel(resource.concours);
  if (!contest) return [{ label: resourceTypeLabel(resource), type: resource.type }];
  if (resource.type !== 'concours' && resource.type !== 'exercice') {
    return [{ label: resourceTypeLabel(resource), type: resource.type }, { label: contest, type: 'concours' }];
  }
  return [{ label: contest, type: 'concours' }];
}

export const resourceBadgeLabel = (resource: Resource): string => resourceBadges(resource).map(b => b.label).join(' · ');
