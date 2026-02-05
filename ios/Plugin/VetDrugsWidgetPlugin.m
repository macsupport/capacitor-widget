#import <Foundation/Foundation.h>
#import <Capacitor/Capacitor.h>

// Define the plugin using the CAP_PLUGIN Macro, and
// each method the plugin supports using the CAP_PLUGIN_METHOD macro.
CAP_PLUGIN(VetDrugsWidgetPlugin, "VetDrugsWidget",
           CAP_PLUGIN_METHOD(isSupported, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(updateRECOVERWidget, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(updateSavedPagesWidget, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(reloadWidgets, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(getWidgetData, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(getSavedPagesData, CAPPluginReturnPromise);
)
