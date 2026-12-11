/**
 * Officer records: copies the app's transactions, stock and stock history into
 * this spreadsheet. Only the "Stock updates" tab sends anything back: corrected
 * stock counts, when someone clicks aCICStance > Apply stock changes.
 * Setup: docs/SHEETS_EXPORT_SETUP.md
 *
 * Script properties (Project Settings), never typed into code or a cell:
 *   SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, EXPORT_KEY
 */
const TABS = [
  {
    name: 'Transactions',
    key: 'transactions',
    columns: [
      ['Ref', 'ref'], ['Date', 'date'], ['Student', 'student'], ['SR Code', 'sr_code'],
      ['Email', 'email'], ['Service', 'service'], ['Items', 'items'], ['Amount', 'amount'],
      ['Status', 'status'], ['Handled by', 'handled_by'], ['Last updated', 'updated'],
    ],
  },
  {
    name: 'Inventory',
    key: 'inventory',
    columns: [
      ['Category', 'category'], ['Item', 'item'], ['Available', 'available'],
      ['Total', 'total'], ['Last updated', 'updated'],
    ],
  },
  {
    name: 'Stock history',
    key: 'stock_history',
    columns: [
      ['Date', 'date'], ['Item', 'item'], ['Available before', 'before'],
      ['Available after', 'after'], ['Change', 'change'], ['Total after', 'total'],
      ['By', 'by'], ['Reason', 'reason'], ['Ref', 'ref'],
    ],
  },
];

// Officers type here. The script reads the rows and only writes the Result column.
const UPDATES = {
  name: 'Stock updates',
  headers: ['Item', 'New available', 'New total', 'Reason', 'Officer', 'Result'],
};

function onOpen() {
  SpreadsheetApp.getUi()
    .createMenu('aCICStance')
    .addItem('Apply stock changes', 'applyStockChanges')
    .addItem('Refresh now', 'refresh')
    .addItem('Turn on automatic refresh', 'install')
    .addToUi();
}

/** Run once: refreshes now, then every 10 minutes. */
function install() {
  ScriptApp.getProjectTriggers()
    .filter((t) => t.getHandlerFunction() === 'refresh')
    .forEach((t) => ScriptApp.deleteTrigger(t));
  ScriptApp.newTrigger('refresh').timeBased().everyMinutes(10).create();
  refresh();
}

function refresh() {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(0)) return; // a refresh is already running
  try {
    const report = fetchReport_();
    TABS.forEach((tab) => writeTab_(tab, report[tab.key]));
    prepareUpdatesTab_(report.inventory);
    writeStatus_('Last successful refresh', new Date(), '');
  } catch (error) {
    // The tabs keep their last good data. Rethrowing makes Google email the owner.
    writeStatus_('Last error', new Date(), String(error));
    throw error;
  } finally {
    lock.releaseLock();
  }
}

function fetchReport_() {
  const response = callApp_('audit_export', {});
  if (response.getResponseCode() !== 200) {
    throw new Error('Report refused (' + response.getResponseCode() + '): ' + response.getContentText());
  }
  return JSON.parse(response.getContentText());
}

/** Calls a database function with the sheet's key added. */
function callApp_(name, params) {
  const props = PropertiesService.getScriptProperties();
  const url = props.getProperty('SUPABASE_URL');
  const apiKey = props.getProperty('SUPABASE_PUBLISHABLE_KEY');
  const exportKey = props.getProperty('EXPORT_KEY');
  if (!url || !apiKey || !exportKey) {
    throw new Error('Set SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY and EXPORT_KEY in Script properties.');
  }

  return UrlFetchApp.fetch(url + '/rest/v1/rpc/' + name, {
    method: 'post',
    contentType: 'application/json',
    headers: { apikey: apiKey },
    payload: JSON.stringify(Object.assign({ p_key: exportKey }, params)),
    muteHttpExceptions: true,
  });
}

/**
 * Sends each filled row that has no Result yet. The Available count on the
 * Inventory tab goes with it, so a change is refused if the app has moved on
 * since the last refresh.
 */
function applyStockChanges() {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(10000)) return;
  let sent = 0;
  try {
    const sheet = sheet_(UPDATES.name);
    const last = sheet.getLastRow();
    if (last < 2) return;
    const shown = {};
    sheet_('Inventory').getDataRange().getValues().slice(1).forEach((r) => {
      shown[label_(r[0], r[1])] = { category: r[0], item: r[1], available: r[2] };
    });

    sheet.getRange(2, 1, last - 1, UPDATES.headers.length).getValues().forEach((row, i) => {
      const [item, available, total, reason, officer, result] = row;
      if (!item || result !== '') return;
      sheet.getRange(i + 2, UPDATES.headers.length).setValue(cell_(applyRow_(shown[item], available, total, reason, officer)));
      sent++;
    });
  } finally {
    lock.releaseLock();
  }
  if (sent) refresh(); // so the tabs show the new counts
}

function applyRow_(current, available, total, reason, officer) {
  if (!current) return 'Not applied: pick an item from the list.';
  const isCount = (v) => v === '' || (typeof v === 'number' && Number.isInteger(v));
  if (!isCount(available) || !isCount(total)) return 'Not applied: counts must be whole numbers.';

  const response = callApp_('sheet_set_stock', {
    p_category: current.category,
    p_item: current.item,
    p_available: available === '' ? null : available,
    p_total: total === '' ? null : total,
    p_expected_available: current.available === '' ? null : current.available,
    p_officer: String(officer),
    p_reason: String(reason),
  });
  if (response.getResponseCode() === 200) return 'Applied ' + new Date().toLocaleString();

  const body = JSON.parse(response.getContentText() || '{}');
  return 'Not applied: ' + (body.message === 'forbidden' ? 'this sheet is not allowed to change stock.' : body.message);
}

function label_(category, item) {
  return category + ' - ' + item;
}

/** Creates the tab once; every refresh only updates the item list in column A. */
function prepareUpdatesTab_(inventory) {
  const sheet = sheet_(UPDATES.name);
  sheet.getRange(1, 1, 1, UPDATES.headers.length).setValues([UPDATES.headers]).setFontWeight('bold');
  sheet.setFrozenRows(1);
  const items = inventory.filter((i) => i.available !== null).map((i) => label_(i.category, i.item));
  if (!items.length) return;
  const rule = SpreadsheetApp.newDataValidation().requireValueInList(items, true).setAllowInvalid(false).build();
  sheet.getRange(2, 1, 500, 1).setDataValidation(rule);
}

function writeTab_(tab, rows) {
  const sheet = sheet_(tab.name);
  const values = [tab.columns.map((c) => c[0])].concat(
    rows.map((row) => tab.columns.map((c) => cell_(row[c[1]]))),
  );
  sheet.clearContents();
  sheet.getRange(1, 1, values.length, tab.columns.length).setValues(values);
  sheet.getRange(1, 1, 1, tab.columns.length).setFontWeight('bold');
  sheet.setFrozenRows(1);
  if (!sheet.getProtections(SpreadsheetApp.ProtectionType.SHEET).length) {
    sheet.protect().setDescription('Filled by the app; edits are overwritten').setWarningOnly(true);
  }
}

/**
 * Numbers stay numbers. Text gets a leading apostrophe (not shown) so that
 * something a user typed can't run as a formula, and an SR Code isn't turned
 * into a date.
 */
function cell_(value) {
  if (value === null || value === undefined) return '';
  return typeof value === 'number' ? value : "'" + value;
}

function writeStatus_(label, when, detail) {
  const sheet = sheet_('Status');
  const row = label === 'Last successful refresh' ? 1 : 2;
  sheet.getRange(row, 1, 1, 3).setValues([[label, when, cell_(detail)]]);
  if (row === 1) sheet.getRange(2, 1, 1, 3).clearContent();
}

function sheet_(name) {
  const book = SpreadsheetApp.getActiveSpreadsheet();
  return book.getSheetByName(name) || book.insertSheet(name);
}
