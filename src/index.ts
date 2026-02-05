import { registerPlugin } from '@capacitor/core';

import type { VetDrugsWidgetPlugin } from './definitions';

const VetDrugsWidget = registerPlugin<VetDrugsWidgetPlugin>('VetDrugsWidget', {
  web: () => import('./web').then(m => new m.VetDrugsWidgetWeb()),
});

export * from './definitions';
export { VetDrugsWidget };
