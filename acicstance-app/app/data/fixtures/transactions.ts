import type { QueueTicket, Transaction } from '../types';

/** Ported from `txDefault` + `txMore` in INDEX.HTML — "View all" reveals `txMore`. */
export const txDefault: Transaction[] = [
  { id: 'TXN-0512', name: 'Free Printing', date: 'Dec 15', pts: '15 pts', status: 'completed', label: 'Completed' },
  { id: 'TXN-0511', name: 'Hygiene Kits', date: 'Dec 14', pts: '20 pts', status: 'queue', label: 'In Queue' },
  { id: 'TXN-0510', name: 'School Supplies', date: 'Dec 12', pts: '10 pts', status: 'pending', label: 'Pending' },
];

export const txMore: Transaction[] = [
  { id: 'TXN-0509', name: 'Free Printing', date: 'Dec 10', pts: '15 pts', status: 'completed', label: 'Completed' },
  { id: 'TXN-0508', name: 'Reviewer Hub', date: 'Dec 08', pts: '5 pts', status: 'completed', label: 'Completed' },
  { id: 'TXN-0507', name: 'DRRM-related Assistance', date: 'Dec 05', pts: '0 pts', status: 'completed', label: 'Completed' },
];

/** Ported from the "Now Serving" card + progress tracker in INDEX.HTML. */
export const queueTicket: QueueTicket = {
  nowServingNumber: '#24-01047',
  myTicketNumber: '#24-01059',
  aheadCount: 3,
  waitMinutesLabel: '~18 min wait',
  stages: [
    { label: 'Uploaded', state: 'done' },
    { label: 'Queued', state: 'active' },
    { label: 'Printing', state: 'pending' },
    { label: 'Ready', state: 'pending' },
  ],
};
