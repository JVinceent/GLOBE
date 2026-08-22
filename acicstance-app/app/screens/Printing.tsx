import React, { useState } from 'react';
import { View } from 'react-native';
import * as DocumentPicker from 'expo-document-picker';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { ServiceCard } from '../components/ServiceCard';
import { Button } from '../components/Button';
import { showToast } from '../state/toastStore';
import { services } from '../data/fixtures/services';
import { paperTypes, colorTypes, qualities } from '../data/fixtures/printing';
import { SERVICE_ICONS } from './home/icons';
import { UploadButton } from './printing/UploadButton';
import { PrintSettingsCard } from './printing/PrintSettingsCard';
import type { PrintState } from './printing/PrintSettingsCard';
import { PrintTotalCard } from './printing/PrintTotalCard';
import type { RootStackParamList } from '../navigation/types';

const printingService = services.find((s) => s.id === 'printing')!;

const INITIAL_STATE: PrintState = {
  paperIdx: 0,
  colorIdx: 0,
  qualityIdx: 2, // High Quality — matches the source's printState default
  arrangeIdx: 0,
  pagesIdx: 0,
  customPages: '',
  copies: 1,
};

/**
 * Phase 11 — Free Printing.
 *
 * Ports INDEX.HTML's `#printingView` (~line 1333) end to end: the photo
 * hero (reusing `ServiceCard`'s `.service-card.has-photo` treatment exactly
 * like the source, still the documented missing-photo gradient fallback —
 * see `ServiceCard.tsx`), local file selection, the print settings editor
 * (paper/color/quality/arrangement/pages/copies), the live-updating total
 * (`updatePrintTotal()`, ~line 2259, ported verbatim), and submit. Front-end
 * only throughout — file selection, price/points math, and "sending to
 * print" are all local/simulated; there is no backend printing service
 * (Migration.md Phase 11's explicit "not backend printing" rule).
 */
export function PrintingScreen() {
  const { spacing } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const [state, setState] = useState<PrintState>(INITIAL_STATE);
  const [fileName, setFileName] = useState<string | null>(null);

  const updateState = (patch: Partial<PrintState>) => setState((prev) => ({ ...prev, ...patch }));

  // Ports `updatePrintTotal()` (~line 2259) verbatim: unit price floors at
  // ₱0.50 no matter how many negative modifiers (Draft + Black & White)
  // stack on top of the cheapest paper.
  const unit = Math.max(0.5, paperTypes[state.paperIdx].rate + qualities[state.qualityIdx].add + colorTypes[state.colorIdx].add);
  const total = unit * state.copies;
  const points = Math.round(total * 10);

  const pickFile = async () => {
    const result = await DocumentPicker.getDocumentAsync({
      type: ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'image/*'],
      copyToCacheDirectory: true,
    });
    if (result.canceled) return;
    setFileName(result.assets[0].name);
  };

  const handleSubmit = () => {
    if (!fileName) {
      showToast('Select a file to print first.', 'error');
      return;
    }
    const ticket = '#24-' + String(Math.floor(1000 + Math.random() * 9000));
    showToast(`Sent to print — ticket ${ticket}.`, 'success');
    navigation.goBack();
    // Ports the submit handler's reset scope exactly (~line 2298-2302): only
    // the file selection is cleared — paper/color/quality/arrangement/pages/
    // copies are untouched there too. (They reset to INITIAL_STATE anyway on
    // next visit here, same as every other screen in this migration, simply
    // because React unmounts this screen when the stack pops back to Home —
    // not because of anything this handler does.)
    setFileName(null);
  };

  return (
    <Screen scroll edges={['bottom']} contentStyle={{ paddingBottom: 26 }}>
      <ServiceCard
        service={printingService}
        icon={SERVICE_ICONS.printing}
        variant="hero"
        topOverlay={<BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back to Home" />}
      />

      <View style={{ paddingHorizontal: spacing.xxl, paddingTop: spacing.sm, gap: spacing.lg }}>
        <UploadButton fileName={fileName} onPress={pickFile} />
        <PrintSettingsCard state={state} onChange={updateState} />
        <PrintTotalCard total={total} points={points} />
        <Button label="Submit print request" onPress={handleSubmit} />
      </View>
    </Screen>
  );
}
