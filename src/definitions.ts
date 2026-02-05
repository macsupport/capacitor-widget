export interface VetDrugsWidgetPlugin {
  /**
   * Check if iOS widgets are supported on this device
   * @returns Promise with support status
   * @since 1.0.0
   */
  isSupported(): Promise<{ supported: boolean }>;

  /**
   * Update the RECOVER Emergency Widget with new weight/species
   * This updates the shared data that the widget reads from.
   * Widget will refresh automatically via WidgetKit timeline.
   *
   * @param options - Widget configuration options
   * @returns Promise with success status
   * @since 1.0.0
   *
   * @example
   * ```typescript
   * await VetDrugsWidget.updateRECOVERWidget({
   *   weight: 25.5,
   *   unit: 'kg',
   *   species: 'canine'
   * });
   * ```
   */
  updateRECOVERWidget(options: RECOVERWidgetOptions): Promise<{ success: boolean }>;

  /**
   * Update the Saved Pages Widget with user's selected pages
   * Each page appears as a tappable link that opens the app to that page.
   *
   * @param options - Pages to display in widget
   * @returns Promise with success status and page count
   * @since 1.1.0
   *
   * @example
   * ```typescript
   * await VetDrugsWidget.updateSavedPagesWidget({
   *   pages: [
   *     { id: '1', name: 'Emergency Kit' },
   *     { id: '2', name: 'Sedation Protocol' }
   *   ]
   * });
   * ```
   */
  updateSavedPagesWidget(options: SavedPagesWidgetOptions): Promise<{ success: boolean; pageCount: number }>;

  /**
   * Force reload all widget timelines
   * Call this when you want widgets to refresh immediately
   *
   * @returns Promise with success status
   * @since 1.0.0
   */
  reloadWidgets(): Promise<{ success: boolean }>;

  /**
   * Get current RECOVER widget configuration from shared storage
   * Useful for debugging or syncing UI with widget state
   *
   * @returns Promise with current widget data
   * @since 1.0.0
   */
  getWidgetData(): Promise<RECOVERWidgetData>;

  /**
   * Get current Saved Pages widget data from shared storage
   * Useful for debugging or syncing UI with widget state
   *
   * @returns Promise with current saved pages data
   * @since 1.1.0
   */
  getSavedPagesData(): Promise<SavedPagesWidgetData>;
}

/**
 * Options for updating the Saved Pages Widget
 */
export interface SavedPagesWidgetOptions {
  /**
   * Array of saved pages to display in widget
   */
  pages: SavedPageItem[];
}

/**
 * Single saved page item for the widget
 */
export interface SavedPageItem {
  /**
   * Unique identifier for the page
   */
  id: string;

  /**
   * Display name for the page (e.g., "Emergency Kit")
   */
  name: string;

  /**
   * Optional custom deep link URL
   * If not provided, will default to: vetdrugs://savedpage/{encodedName}
   */
  url?: string;

  /**
   * Number of drugs in this page (for display in widget)
   */
  drugCount?: number;
}

/**
 * Current Saved Pages widget data stored in shared container
 */
export interface SavedPagesWidgetData {
  /**
   * Array of saved pages currently configured
   */
  pages: SavedPageItem[];

  /**
   * Number of pages currently configured
   */
  pageCount: number;

  /**
   * Last update timestamp (milliseconds since epoch)
   */
  lastUpdated: number;
}

/**
 * Options for updating the RECOVER Emergency Widget
 */
export interface RECOVERWidgetOptions {
  /**
   * Patient weight value
   * @example 25.5
   */
  weight: number;

  /**
   * Weight unit
   * @default 'kg'
   */
  unit?: 'kg' | 'lbs';

  /**
   * Animal species for dose calculations
   * @default 'canine'
   */
  species?: 'canine' | 'feline';
}

/**
 * Current widget data stored in shared container
 */
export interface RECOVERWidgetData {
  /**
   * Current configured weight
   */
  weight: number;

  /**
   * Current weight unit
   */
  unit: 'kg' | 'lbs';

  /**
   * Current species
   */
  species: 'canine' | 'feline';

  /**
   * Calculated drug doses for current weight
   */
  drugs: CalculatedDrug[];

  /**
   * Last update timestamp (milliseconds since epoch)
   */
  lastUpdated: number;
}

/**
 * Single calculated drug dose for RECOVER protocol
 */
export interface CalculatedDrug {
  /**
   * Drug name (e.g., "Atropine")
   */
  name: string;

  /**
   * Calculated dose string (e.g., "1.02 mg")
   */
  dose: string;

  /**
   * Route of administration (e.g., "IV", "IV/IT")
   */
  route: string;

  /**
   * Base dose per kg (for calculation)
   */
  dosePerKg: number;

  /**
   * Dose unit (e.g., "mg", "mcg", "U")
   */
  doseUnit: string;

  /**
   * Additional notes or indications
   */
  notes?: string;

  /**
   * Icon name for SF Symbols (iOS)
   */
  icon?: string;
}
