import React, { useCallback, useEffect } from 'react';
import { StatusBar } from 'expo-status-bar';
import * as SplashScreen from 'expo-splash-screen';
import { useFonts } from 'expo-font';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { NavigationContainer } from '@react-navigation/native';
import { RootNavigator, makeNavigationTheme } from './app/navigation';
import { Toast } from './app/components/Toast';
import { fontsToLoad } from './app/theme/typography';
import { useTheme } from './app/theme';

// Keep the native splash visible until fonts are ready — Phase 0's "fonts/assets
// load" smoke-test criterion. Phase 1 replaces this with the source's real
// branded splash screen (blue icon tile, ~3s hold); this only covers asset load.
SplashScreen.preventAutoHideAsync().catch(() => {});

function AppShell() {
  const { colors } = useTheme();
  const navigationTheme = makeNavigationTheme(colors);

  return (
    <NavigationContainer theme={navigationTheme}>
      <RootNavigator />
      <Toast />
      <StatusBar style={colors.mode === 'dark' ? 'light' : 'dark'} />
    </NavigationContainer>
  );
}

export default function App() {
  const [fontsLoaded, fontError] = useFonts(fontsToLoad);

  const onLayoutRootView = useCallback(async () => {
    if (fontsLoaded || fontError) {
      await SplashScreen.hideAsync();
    }
  }, [fontsLoaded, fontError]);

  useEffect(() => {
    onLayoutRootView();
  }, [onLayoutRootView]);

  if (!fontsLoaded && !fontError) {
    return null;
  }

  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SafeAreaProvider>
        <AppShell />
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}
