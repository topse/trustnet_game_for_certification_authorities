/// What the console says was presented for a flawless connection (P1).
const neighbourSourceName = 'Nachbarzertifikat';

/// The same for a certificate of a pupils' company (P2).
String studentSourceName(String company) => 'Zertifikat von $company';

/// The same for a stolen one (S3).
String stolenSourceName(String company) =>
    'S3 – Gestohlenes Zertifikat von $company';
