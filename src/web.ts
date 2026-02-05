import { WebPlugin } from '@capacitor/core';

import type {
  VetDrugsWidgetPlugin,
  RECOVERWidgetOptions,
  RECOVERWidgetData,
  SavedPagesWidgetOptions,
  SavedPagesWidgetData,
} from './definitions';

export class VetDrugsWidgetWeb extends WebPlugin implements VetDrugsWidgetPlugin {
  async isSupported(): Promise<{ supported: boolean }> {
    console.log('VetDrugsWidget: Web platform does not support widgets');
    return { supported: false };
  }

  async updateRECOVERWidget(_options: RECOVERWidgetOptions): Promise<{ success: boolean }> {
    console.log('VetDrugsWidget: updateRECOVERWidget not available on web');
    return { success: false };
  }

  async updateSavedPagesWidget(_options: SavedPagesWidgetOptions): Promise<{ success: boolean; pageCount: number }> {
    console.log('VetDrugsWidget: updateSavedPagesWidget not available on web');
    return { success: false, pageCount: 0 };
  }

  async reloadWidgets(): Promise<{ success: boolean }> {
    console.log('VetDrugsWidget: reloadWidgets not available on web');
    return { success: false };
  }

  async getWidgetData(): Promise<RECOVERWidgetData> {
    console.log('VetDrugsWidget: getWidgetData not available on web');
    return {
      weight: 0,
      unit: 'kg',
      species: 'canine',
      drugs: [],
      lastUpdated: Date.now(),
    };
  }

  async getSavedPagesData(): Promise<SavedPagesWidgetData> {
    console.log('VetDrugsWidget: getSavedPagesData not available on web');
    return {
      pages: [],
      pageCount: 0,
      lastUpdated: Date.now(),
    };
  }
}
