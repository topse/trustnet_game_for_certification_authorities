/// The customers of Katalog §2.1.
const customerCatalog = [
  (name: 'Müller GmbH', slug: 'mueller'),
  (name: 'Bäckerei Schmidt', slug: 'schmidt'),
  (name: 'Autohaus Weber', slug: 'weber'),
  (name: 'Praxis Dr. Klein', slug: 'klein'),
  (name: 'Fahrrad Hoffmann', slug: 'hoffmann'),
  (name: 'Stadtwerke Neustadt', slug: 'stadtwerke'),
  (name: 'Buchhandlung Lange', slug: 'lange'),
  (name: 'Tischlerei Krüger', slug: 'krueger'),
  (name: 'Reisebüro Sommer', slug: 'sommer'),
  (name: 'Apotheke am Markt', slug: 'apotheke'),
  (name: 'Kanzlei Becker', slug: 'becker'),
  (name: 'Gärtnerei Vogel', slug: 'vogel'),
  (name: 'Sportverein Eintracht', slug: 'eintracht'),
  (name: 'Hotel Seeblick', slug: 'seeblick'),
  (name: 'Elektro Schulz', slug: 'schulz'),
  (name: 'Musikschule Wagner', slug: 'wagner'),
];

/// How many of them each company gets.
const customersPerCompany = 6;

/// For each customer slug one that nobody has and that differs from it in a
/// single character, replaced by what looks like it (Katalog §5, N5).
const confusableSlugs = {
  'mueller': 'rnueller',
  'schmidt': 'schrnidt',
  'weber': 'vveber',
  'klein': 'kiein',
  'hoffmann': 'hoffrnann',
  'stadtwerke': 'stadtvverke',
  'lange': 'iange',
  'krueger': 'krueqer',
  'sommer': 'somrner',
  'apotheke': 'ap0theke',
  'becker': 'beeker',
  'vogel': 'voqel',
  'eintracht': 'elntracht',
  'seeblick': 'seebiick',
  'schulz': 'schuiz',
  'wagner': 'waqner',
};
