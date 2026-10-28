import { collection, getDocs } from 'firebase/firestore';
import type { Exercise } from '../types';
import { parseCatalogExercise } from '../utils/exercises';
import { db } from './firebase';

export const loadExerciseCatalog = async (): Promise<Exercise[]> => {
  if (!db) throw new Error('Firebase is not configured.');

  const snapshot = await getDocs(collection(db, 'exercises'));
  return snapshot.docs
    .map(document => parseCatalogExercise(document.id, document.data()))
    .sort((first, second) => first.name.localeCompare(second.name));
};