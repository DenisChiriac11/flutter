import '../models/station.dart';

/// Comprehensive list of all Romania Police Stations
/// Covers all 41 counties plus Bucharest
List<Station> getAllRomaniaPoliceStations() {
  return [
    // ========== BUCHAREST (București) ==========
    Station(id: '1', name: 'Inspectoratul General al Poliției Române', county: 'București', latitude: 44.4268, longitude: 26.1025),
    Station(id: '2', name: 'Poliția de Proximitate Sector 1', county: 'București', latitude: 44.4268, longitude: 26.1025),
    Station(id: '3', name: 'Poliția de Proximitate Sector 2', county: 'București', latitude: 44.4170, longitude: 26.1180),
    Station(id: '4', name: 'Poliția de Proximitate Sector 3', county: 'București', latitude: 44.4050, longitude: 26.0950),
    Station(id: '5', name: 'Poliția de Proximitate Sector 4', county: 'București', latitude: 44.3850, longitude: 26.1050),
    Station(id: '6', name: 'Poliția de Proximitate Sector 5', county: 'București', latitude: 44.3950, longitude: 26.0850),
    Station(id: '7', name: 'Poliția de Proximitate Sector 6', county: 'București', latitude: 44.3750, longitude: 26.1150),
    Station(id: '8', name: 'Poliția Rutieră București', county: 'București', latitude: 44.4268, longitude: 26.1025),
    Station(id: '9', name: 'Poliția de Frontieră București', county: 'București', latitude: 44.4268, longitude: 26.1025),

    // ========== ALBA ==========
    Station(id: '10', name: 'Inspectoratul de Poliție Alba', county: 'Alba', latitude: 46.0667, longitude: 23.5833),
    Station(id: '11', name: 'Poliția Locală Alba Iulia', county: 'Alba', latitude: 46.0667, longitude: 23.5833),
    Station(id: '12', name: 'Poliția Locală Aiud', county: 'Alba', latitude: 46.2833, longitude: 23.7167),
    Station(id: '13', name: 'Poliția Locală Blaj', county: 'Alba', latitude: 46.1750, longitude: 23.9167),
    Station(id: '14', name: 'Poliția Locală Sebeș', county: 'Alba', latitude: 45.9667, longitude: 23.5667),
    Station(id: '15', name: 'Poliția Locală Zlatna', county: 'Alba', latitude: 46.1167, longitude: 23.2167),

    // ========== ARAD ==========
    Station(id: '16', name: 'Inspectoratul de Poliție Arad', county: 'Arad', latitude: 46.1843, longitude: 21.3198),
    Station(id: '17', name: 'Poliția Locală Arad', county: 'Arad', latitude: 46.1843, longitude: 21.3198),
    Station(id: '18', name: 'Poliția Locală Ineu', county: 'Arad', latitude: 46.4333, longitude: 21.8333),
    Station(id: '19', name: 'Poliția Locală Lipova', county: 'Arad', latitude: 46.0833, longitude: 21.7000),
    Station(id: '20', name: 'Poliția Locală Nădlac', county: 'Arad', latitude: 46.1667, longitude: 20.7500),

    // ========== ARGEȘ ==========
    Station(id: '21', name: 'Inspectoratul de Poliție Argeș', county: 'Argeș', latitude: 44.8488, longitude: 24.8692),
    Station(id: '22', name: 'Poliția Locală Pitești', county: 'Argeș', latitude: 44.8488, longitude: 24.8692),
    Station(id: '23', name: 'Poliția Locală Câmpulung', county: 'Argeș', latitude: 45.2667, longitude: 25.0500),
    Station(id: '24', name: 'Poliția Locală Curtea de Argeș', county: 'Argeș', latitude: 45.1333, longitude: 24.6833),
    Station(id: '25', name: 'Poliția Locală Mioveni', county: 'Argeș', latitude: 44.9500, longitude: 24.9333),

    // ========== BACĂU ==========
    Station(id: '26', name: 'Inspectoratul de Poliție Bacău', county: 'Bacău', latitude: 46.5747, longitude: 26.9207),
    Station(id: '27', name: 'Poliția Locală Bacău', county: 'Bacău', latitude: 46.5747, longitude: 26.9207),
    Station(id: '28', name: 'Poliția Locală Moinești', county: 'Bacău', latitude: 46.4667, longitude: 26.4833),
    Station(id: '29', name: 'Poliția Locală Onești', county: 'Bacău', latitude: 46.2500, longitude: 26.7667),
    Station(id: '30', name: 'Poliția Locală Comănești', county: 'Bacău', latitude: 46.4167, longitude: 26.4333),

    // ========== BIHOR ==========
    Station(id: '31', name: 'Inspectoratul de Poliție Bihor', county: 'Bihor', latitude: 47.0400, longitude: 21.9366),
    Station(id: '32', name: 'Poliția Locală Oradea', county: 'Bihor', latitude: 47.0400, longitude: 21.9366),
    Station(id: '33', name: 'Poliția Locală Beiuș', county: 'Bihor', latitude: 46.6667, longitude: 22.3500),
    Station(id: '34', name: 'Poliția Locală Marghita', county: 'Bihor', latitude: 47.3500, longitude: 22.3333),
    Station(id: '35', name: 'Poliția Locală Salonta', county: 'Bihor', latitude: 47.2000, longitude: 21.9333),

    // ========== BISTRIȚA-NĂSĂUD ==========
    Station(id: '36', name: 'Inspectoratul de Poliție Bistrița-Năsăud', county: 'Bistrița-Năsăud', latitude: 47.1333, longitude: 24.4833),
    Station(id: '37', name: 'Poliția Locală Bistrița', county: 'Bistrița-Năsăud', latitude: 47.1333, longitude: 24.4833),
    Station(id: '38', name: 'Poliția Locală Năsăud', county: 'Bistrița-Năsăud', latitude: 47.2833, longitude: 24.4000),
    Station(id: '39', name: 'Poliția Locală Sângeorz-Băi', county: 'Bistrița-Năsăud', latitude: 47.3667, longitude: 24.6833),

    // ========== BOTOȘANI ==========
    Station(id: '40', name: 'Inspectoratul de Poliție Botoșani', county: 'Botoșani', latitude: 47.7500, longitude: 26.6667),
    Station(id: '41', name: 'Poliția Locală Botoșani', county: 'Botoșani', latitude: 47.7500, longitude: 26.6667),
    Station(id: '42', name: 'Poliția Locală Dorohoi', county: 'Botoșani', latitude: 47.9500, longitude: 26.4000),
    Station(id: '43', name: 'Poliția Locală Săveni', county: 'Botoșani', latitude: 47.9500, longitude: 26.8667),

    // ========== BRAȘOV ==========
    Station(id: '44', name: 'Inspectoratul de Poliție Brașov', county: 'Brașov', latitude: 45.6408, longitude: 24.5727),
    Station(id: '45', name: 'Poliția Locală Brașov', county: 'Brașov', latitude: 45.6408, longitude: 24.5727),
    Station(id: '46', name: 'Poliția Locală Codlea', county: 'Brașov', latitude: 45.7000, longitude: 25.4500),
    Station(id: '47', name: 'Poliția Locală Făgăraș', county: 'Brașov', latitude: 45.8500, longitude: 24.9667),
    Station(id: '48', name: 'Poliția Locală Săcele', county: 'Brașov', latitude: 45.6167, longitude: 25.7000),
    Station(id: '49', name: 'Poliția Locală Râșnov', county: 'Brașov', latitude: 45.5833, longitude: 25.4500),

    // ========== BRĂILA ==========
    Station(id: '50', name: 'Inspectoratul de Poliție Brăila', county: 'Brăila', latitude: 45.2667, longitude: 27.9833),
    Station(id: '51', name: 'Poliția Locală Brăila', county: 'Brăila', latitude: 45.2667, longitude: 27.9833),
    Station(id: '52', name: 'Poliția Locală Făurei', county: 'Brăila', latitude: 45.0833, longitude: 27.2667),
    Station(id: '53', name: 'Poliția Locală Ianca', county: 'Brăila', latitude: 45.1333, longitude: 27.4500),

    // ========== BUZĂU ==========
    Station(id: '54', name: 'Inspectoratul de Poliție Buzău', county: 'Buzău', latitude: 45.1500, longitude: 26.8167),
    Station(id: '55', name: 'Poliția Locală Buzău', county: 'Buzău', latitude: 45.1500, longitude: 26.8167),
    Station(id: '56', name: 'Poliția Locală Râmnicu Sărat', county: 'Buzău', latitude: 45.3833, longitude: 27.0500),
    Station(id: '57', name: 'Poliția Locală Pătârlagele', county: 'Buzău', latitude: 45.3167, longitude: 26.3500),

    // ========== CARAȘ-SEVERIN ==========
    Station(id: '58', name: 'Inspectoratul de Poliție Caraș-Severin', county: 'Caraș-Severin', latitude: 45.3500, longitude: 21.9000),
    Station(id: '59', name: 'Poliția Locală Reșița', county: 'Caraș-Severin', latitude: 45.3000, longitude: 21.8833),
    Station(id: '60', name: 'Poliția Locală Caransebeș', county: 'Caraș-Severin', latitude: 45.4167, longitude: 22.2167),
    Station(id: '61', name: 'Poliția Locală Oravița', county: 'Caraș-Severin', latitude: 45.0333, longitude: 21.6833),

    // ========== CĂLĂRAȘI ==========
    Station(id: '62', name: 'Inspectoratul de Poliție Călărași', county: 'Călărași', latitude: 44.2000, longitude: 27.3333),
    Station(id: '63', name: 'Poliția Locală Călărași', county: 'Călărași', latitude: 44.2000, longitude: 27.3333),
    Station(id: '64', name: 'Poliția Locală Oltenița', county: 'Călărași', latitude: 44.0833, longitude: 26.6333),
    Station(id: '65', name: 'Poliția Locală Budești', county: 'Călărași', latitude: 44.2333, longitude: 26.4667),

    // ========== CLUJ ==========
    Station(id: '66', name: 'Inspectoratul de Poliție Cluj', county: 'Cluj', latitude: 46.7712, longitude: 23.6236),
    Station(id: '67', name: 'Poliția Locală Cluj-Napoca', county: 'Cluj', latitude: 46.7697, longitude: 23.6236),
    Station(id: '68', name: 'Poliția Locală Dej', county: 'Cluj', latitude: 47.1500, longitude: 23.8667),
    Station(id: '69', name: 'Poliția Locală Gherla', county: 'Cluj', latitude: 47.0333, longitude: 23.9167),
    Station(id: '70', name: 'Poliția Locală Turda', county: 'Cluj', latitude: 46.5667, longitude: 23.7833),
    Station(id: '71', name: 'Poliția Locală Câmpia Turzii', county: 'Cluj', latitude: 46.5500, longitude: 23.8833),

    // ========== CONSTANȚA ==========
    Station(id: '72', name: 'Inspectoratul de Poliție Constanța', county: 'Constanța', latitude: 44.1598, longitude: 28.6611),
    Station(id: '73', name: 'Poliția Locală Constanța', county: 'Constanța', latitude: 44.1598, longitude: 28.6611),
    Station(id: '74', name: 'Poliția Locală Mangalia', county: 'Constanța', latitude: 43.8167, longitude: 28.5833),
    Station(id: '75', name: 'Poliția Locală Medgidia', county: 'Constanța', latitude: 44.2500, longitude: 28.2667),
    Station(id: '76', name: 'Poliția Locală Cernavodă', county: 'Constanța', latitude: 44.3333, longitude: 28.0333),
    Station(id: '77', name: 'Poliția Locală Năvodari', county: 'Constanța', latitude: 44.3167, longitude: 28.6167),

    // ========== COVASNA ==========
    Station(id: '78', name: 'Inspectoratul de Poliție Covasna', county: 'Covasna', latitude: 45.8667, longitude: 26.1833),
    Station(id: '79', name: 'Poliția Locală Sfântu Gheorghe', county: 'Covasna', latitude: 45.8667, longitude: 26.1833),
    Station(id: '80', name: 'Poliția Locală Târgu Secuiesc', county: 'Covasna', latitude: 46.0000, longitude: 26.1333),
    Station(id: '81', name: 'Poliția Locală Covasna', county: 'Covasna', latitude: 45.8500, longitude: 26.1833),

    // ========== DÂMBOVIȚA ==========
    Station(id: '82', name: 'Inspectoratul de Poliție Dâmbovița', county: 'Dâmbovița', latitude: 44.9167, longitude: 25.4500),
    Station(id: '83', name: 'Poliția Locală Târgoviște', county: 'Dâmbovița', latitude: 44.9167, longitude: 25.4500),
    Station(id: '84', name: 'Poliția Locală Moreni', county: 'Dâmbovița', latitude: 44.9833, longitude: 25.6333),
    Station(id: '85', name: 'Poliția Locală Pucioasa', county: 'Dâmbovița', latitude: 45.0833, longitude: 25.4333),
    Station(id: '86', name: 'Poliția Locală Găești', county: 'Dâmbovița', latitude: 44.7167, longitude: 25.3167),

    // ========== DOLJ ==========
    Station(id: '87', name: 'Inspectoratul de Poliție Dolj', county: 'Dolj', latitude: 44.3302, longitude: 23.8103),
    Station(id: '88', name: 'Poliția Locală Craiova', county: 'Dolj', latitude: 44.3302, longitude: 23.8103),
    Station(id: '89', name: 'Poliția Locală Băilești', county: 'Dolj', latitude: 44.0167, longitude: 23.3500),
    Station(id: '90', name: 'Poliția Locală Calafat', county: 'Dolj', latitude: 43.9833, longitude: 22.9333),
    Station(id: '91', name: 'Poliția Locală Filiași', county: 'Dolj', latitude: 44.5500, longitude: 23.5167),

    // ========== GALAȚI ==========
    Station(id: '92', name: 'Inspectoratul de Poliție Galați', county: 'Galați', latitude: 45.4352, longitude: 28.0643),
    Station(id: '93', name: 'Poliția Locală Galați', county: 'Galați', latitude: 45.4352, longitude: 28.0643),
    Station(id: '94', name: 'Poliția Locală Tecuci', county: 'Galați', latitude: 45.8500, longitude: 27.4167),
    Station(id: '95', name: 'Poliția Locală Târgu Bujor', county: 'Galați', latitude: 45.8667, longitude: 27.9000),
    Station(id: '96', name: 'Poliția Locală Berești', county: 'Galați', latitude: 46.0833, longitude: 27.8833),

    // ========== GIURGIU ==========
    Station(id: '97', name: 'Inspectoratul de Poliție Giurgiu', county: 'Giurgiu', latitude: 43.9000, longitude: 25.9667),
    Station(id: '98', name: 'Poliția Locală Giurgiu', county: 'Giurgiu', latitude: 43.9000, longitude: 25.9667),
    Station(id: '99', name: 'Poliția Locală Bolintin-Vale', county: 'Giurgiu', latitude: 44.4500, longitude: 25.7500),

    // ========== GORJ ==========
    Station(id: '100', name: 'Inspectoratul de Poliție Gorj', county: 'Gorj', latitude: 45.0333, longitude: 23.2833),
    Station(id: '101', name: 'Poliția Locală Târgu Jiu', county: 'Gorj', latitude: 45.0333, longitude: 23.2833),
    Station(id: '102', name: 'Poliția Locală Motru', county: 'Gorj', latitude: 44.8000, longitude: 22.9667),
    Station(id: '103', name: 'Poliția Locală Rovinari', county: 'Gorj', latitude: 44.9167, longitude: 23.1167),

    // ========== HARGHITA ==========
    Station(id: '104', name: 'Inspectoratul de Poliție Harghita', county: 'Harghita', latitude: 46.3667, longitude: 25.8000),
    Station(id: '105', name: 'Poliția Locală Miercurea Ciuc', county: 'Harghita', latitude: 46.3667, longitude: 25.8000),
    Station(id: '106', name: 'Poliția Locală Odorheiu Secuiesc', county: 'Harghita', latitude: 46.3000, longitude: 25.3000),
    Station(id: '107', name: 'Poliția Locală Gheorgheni', county: 'Harghita', latitude: 46.7167, longitude: 25.5833),
    Station(id: '108', name: 'Poliția Locală Toplița', county: 'Harghita', latitude: 46.9167, longitude: 25.3500),

    // ========== HUNEDOARA ==========
    Station(id: '109', name: 'Inspectoratul de Poliție Hunedoara', county: 'Hunedoara', latitude: 45.7500, longitude: 22.9000),
    Station(id: '110', name: 'Poliția Locală Deva', county: 'Hunedoara', latitude: 45.8833, longitude: 22.9000),
    Station(id: '111', name: 'Poliția Locală Hunedoara', county: 'Hunedoara', latitude: 45.7500, longitude: 22.9000),
    Station(id: '112', name: 'Poliția Locală Petroșani', county: 'Hunedoara', latitude: 45.4167, longitude: 23.3667),
    Station(id: '113', name: 'Poliția Locală Orăștie', county: 'Hunedoara', latitude: 45.8333, longitude: 23.2000),
    Station(id: '114', name: 'Poliția Locală Brad', county: 'Hunedoara', latitude: 46.1333, longitude: 22.7833),

    // ========== IALOMIȚA ==========
    Station(id: '115', name: 'Inspectoratul de Poliție Ialomița', county: 'Ialomița', latitude: 44.5667, longitude: 27.2500),
    Station(id: '116', name: 'Poliția Locală Slobozia', county: 'Ialomița', latitude: 44.5667, longitude: 27.2500),
    Station(id: '117', name: 'Poliția Locală Fetești', county: 'Ialomița', latitude: 44.3833, longitude: 27.8333),
    Station(id: '118', name: 'Poliția Locală Urziceni', county: 'Ialomița', latitude: 44.7167, longitude: 26.6333),

    // ========== IAȘI ==========
    Station(id: '119', name: 'Inspectoratul de Poliție Iași', county: 'Iași', latitude: 47.1584, longitude: 27.5883),
    Station(id: '120', name: 'Poliția Locală Iași', county: 'Iași', latitude: 47.1584, longitude: 27.5883),
    Station(id: '121', name: 'Poliția Locală Pașcani', county: 'Iași', latitude: 47.2500, longitude: 26.7167),
    Station(id: '122', name: 'Poliția Locală Hârlău', county: 'Iași', latitude: 47.4333, longitude: 26.9000),
    Station(id: '123', name: 'Poliția Locală Târgu Frumos', county: 'Iași', latitude: 47.2000, longitude: 27.0000),

    // ========== ILFOV ==========
    Station(id: '124', name: 'Inspectoratul de Poliție Ilfov', county: 'Ilfov', latitude: 44.4333, longitude: 26.1000),
    Station(id: '125', name: 'Poliția Locală Buftea', county: 'Ilfov', latitude: 44.5667, longitude: 25.9500),
    Station(id: '126', name: 'Poliția Locală Otopeni', county: 'Ilfov', latitude: 44.5500, longitude: 26.0667),
    Station(id: '127', name: 'Poliția Locală Pantelimon', county: 'Ilfov', latitude: 44.4500, longitude: 26.2000),

    // ========== MARAMUREȘ ==========
    Station(id: '128', name: 'Inspectoratul de Poliție Maramureș', county: 'Maramureș', latitude: 47.6667, longitude: 23.5667),
    Station(id: '129', name: 'Poliția Locală Baia Mare', county: 'Maramureș', latitude: 47.6667, longitude: 23.5667),
    Station(id: '130', name: 'Poliția Locală Sighetu Marmației', county: 'Maramureș', latitude: 47.9333, longitude: 23.8833),
    Station(id: '131', name: 'Poliția Locală Borșa', county: 'Maramureș', latitude: 47.6500, longitude: 24.6667),
    Station(id: '132', name: 'Poliția Locală Vișeu de Sus', county: 'Maramureș', latitude: 47.7167, longitude: 24.4333),

    // ========== MEHEDINȚI ==========
    Station(id: '133', name: 'Inspectoratul de Poliție Mehedinți', county: 'Mehedinți', latitude: 44.6333, longitude: 22.6500),
    Station(id: '134', name: 'Poliția Locală Drobeta-Turnu Severin', county: 'Mehedinți', latitude: 44.6333, longitude: 22.6500),
    Station(id: '135', name: 'Poliția Locală Orșova', county: 'Mehedinți', latitude: 44.7167, longitude: 22.3833),
    Station(id: '136', name: 'Poliția Locală Strehaia', county: 'Mehedinți', latitude: 44.6167, longitude: 23.2000),

    // ========== MUREȘ ==========
    Station(id: '137', name: 'Inspectoratul de Poliție Mureș', county: 'Mureș', latitude: 46.5500, longitude: 24.5667),
    Station(id: '138', name: 'Poliția Locală Târgu Mureș', county: 'Mureș', latitude: 46.5500, longitude: 24.5667),
    Station(id: '139', name: 'Poliția Locală Reghin', county: 'Mureș', latitude: 46.7667, longitude: 24.7000),
    Station(id: '140', name: 'Poliția Locală Sighișoara', county: 'Mureș', latitude: 46.2167, longitude: 24.7833),
    Station(id: '141', name: 'Poliția Locală Târnăveni', county: 'Mureș', latitude: 46.3333, longitude: 24.3000),

    // ========== NEAMȚ ==========
    Station(id: '142', name: 'Inspectoratul de Poliție Neamț', county: 'Neamț', latitude: 47.2000, longitude: 26.3667),
    Station(id: '143', name: 'Poliția Locală Piatra Neamț', county: 'Neamț', latitude: 46.9333, longitude: 26.3667),
    Station(id: '144', name: 'Poliția Locală Roman', county: 'Neamț', latitude: 46.9167, longitude: 26.9167),
    Station(id: '145', name: 'Poliția Locală Târgu Neamț', county: 'Neamț', latitude: 47.2000, longitude: 26.3667),
    Station(id: '146', name: 'Poliția Locală Bicaz', county: 'Neamț', latitude: 46.9167, longitude: 26.0833),

    // ========== OLT ==========
    Station(id: '147', name: 'Inspectoratul de Poliție Olt', county: 'Olt', latitude: 44.1667, longitude: 24.5000),
    Station(id: '148', name: 'Poliția Locală Slatina', county: 'Olt', latitude: 44.4333, longitude: 24.3667),
    Station(id: '149', name: 'Poliția Locală Caracal', county: 'Olt', latitude: 44.1167, longitude: 24.3500),
    Station(id: '150', name: 'Poliția Locală Corabia', county: 'Olt', latitude: 43.7833, longitude: 24.5000),
    Station(id: '151', name: 'Poliția Locală Balș', county: 'Olt', latitude: 44.3500, longitude: 24.1000),

    // ========== PRAHOVA ==========
    Station(id: '152', name: 'Inspectoratul de Poliție Prahova', county: 'Prahova', latitude: 44.9394, longitude: 25.5457),
    Station(id: '153', name: 'Poliția Locală Ploiești', county: 'Prahova', latitude: 44.9394, longitude: 25.5457),
    Station(id: '154', name: 'Poliția Locală Câmpina', county: 'Prahova', latitude: 45.1167, longitude: 25.7333),
    Station(id: '155', name: 'Poliția Locală Băicoi', county: 'Prahova', latitude: 45.0333, longitude: 25.8500),
    Station(id: '156', name: 'Poliția Locală Breaza', county: 'Prahova', latitude: 45.1833, longitude: 25.6667),
    Station(id: '157', name: 'Poliția Locală Mizil', county: 'Prahova', latitude: 45.0000, longitude: 26.4500),

    // ========== SĂLAJ ==========
    Station(id: '158', name: 'Inspectoratul de Poliție Sălaj', county: 'Sălaj', latitude: 47.2000, longitude: 23.0500),
    Station(id: '159', name: 'Poliția Locală Zalău', county: 'Sălaj', latitude: 47.2000, longitude: 23.0500),
    Station(id: '160', name: 'Poliția Locală Jibou', county: 'Sălaj', latitude: 47.2667, longitude: 23.2500),
    Station(id: '161', name: 'Poliția Locală Șimleu Silvaniei', county: 'Sălaj', latitude: 47.2333, longitude: 22.8000),

    // ========== SATU MARE ==========
    Station(id: '162', name: 'Inspectoratul de Poliție Satu Mare', county: 'Satu Mare', latitude: 47.8000, longitude: 22.8833),
    Station(id: '163', name: 'Poliția Locală Satu Mare', county: 'Satu Mare', latitude: 47.8000, longitude: 22.8833),
    Station(id: '164', name: 'Poliția Locală Carei', county: 'Satu Mare', latitude: 47.6833, longitude: 22.4667),
    Station(id: '165', name: 'Poliția Locală Negrești-Oaș', county: 'Satu Mare', latitude: 47.8667, longitude: 23.4333),

    // ========== SIBIU ==========
    Station(id: '166', name: 'Inspectoratul de Poliție Sibiu', county: 'Sibiu', latitude: 45.7979, longitude: 24.1450),
    Station(id: '167', name: 'Poliția Locală Sibiu', county: 'Sibiu', latitude: 45.7979, longitude: 24.1450),
    Station(id: '168', name: 'Poliția Locală Mediaș', county: 'Sibiu', latitude: 46.1667, longitude: 24.3500),
    Station(id: '169', name: 'Poliția Locală Cisnădie', county: 'Sibiu', latitude: 45.7167, longitude: 24.1500),
    Station(id: '170', name: 'Poliția Locală Agnita', county: 'Sibiu', latitude: 45.9667, longitude: 24.6167),

    // ========== SUCEAVA ==========
    Station(id: '171', name: 'Inspectoratul de Poliție Suceava', county: 'Suceava', latitude: 47.6333, longitude: 26.2500),
    Station(id: '172', name: 'Poliția Locală Suceava', county: 'Suceava', latitude: 47.6333, longitude: 26.2500),
    Station(id: '173', name: 'Poliția Locală Fălticeni', county: 'Suceava', latitude: 47.4667, longitude: 26.3000),
    Station(id: '174', name: 'Poliția Locală Rădăuți', county: 'Suceava', latitude: 47.8500, longitude: 25.9167),
    Station(id: '175', name: 'Poliția Locală Câmpulung Moldovenesc', county: 'Suceava', latitude: 47.5333, longitude: 25.5667),
    Station(id: '176', name: 'Poliția Locală Vatra Dornei', county: 'Suceava', latitude: 47.3500, longitude: 25.3500),

    // ========== TELEORMAN ==========
    Station(id: '177', name: 'Inspectoratul de Poliție Teleorman', county: 'Teleorman', latitude: 43.8167, longitude: 25.1000),
    Station(id: '178', name: 'Poliția Locală Alexandria', county: 'Teleorman', latitude: 43.9833, longitude: 25.3333),
    Station(id: '179', name: 'Poliția Locală Roșiorii de Vede', county: 'Teleorman', latitude: 44.1167, longitude: 24.9833),
    Station(id: '180', name: 'Poliția Locală Turnu Măgurele', county: 'Teleorman', latitude: 43.7500, longitude: 24.8667),
    Station(id: '181', name: 'Poliția Locală Zimnicea', county: 'Teleorman', latitude: 43.6500, longitude: 25.3667),

    // ========== TIMIȘ ==========
    Station(id: '182', name: 'Inspectoratul de Poliție Timiș', county: 'Timiș', latitude: 45.7489, longitude: 21.2087),
    Station(id: '183', name: 'Poliția Locală Timișoara', county: 'Timiș', latitude: 45.7489, longitude: 21.2087),
    Station(id: '184', name: 'Poliția Locală Lugoj', county: 'Timiș', latitude: 45.6833, longitude: 21.9000),
    Station(id: '185', name: 'Poliția Locală Sânnicolau Mare', county: 'Timiș', latitude: 46.0833, longitude: 20.6333),
    Station(id: '186', name: 'Poliția Locală Jimbolia', county: 'Timiș', latitude: 45.8000, longitude: 21.7167),
    Station(id: '187', name: 'Poliția Locală Recaș', county: 'Timiș', latitude: 45.8333, longitude: 21.5167),

    // ========== TULCEA ==========
    Station(id: '188', name: 'Inspectoratul de Poliție Tulcea', county: 'Tulcea', latitude: 45.1833, longitude: 28.8000),
    Station(id: '189', name: 'Poliția Locală Tulcea', county: 'Tulcea', latitude: 45.1833, longitude: 28.8000),
    Station(id: '190', name: 'Poliția Locală Măcin', county: 'Tulcea', latitude: 45.2500, longitude: 28.1333),
    Station(id: '191', name: 'Poliția Locală Isaccea', county: 'Tulcea', latitude: 45.2667, longitude: 28.4667),

    // ========== VÂLCEA ==========
    Station(id: '192', name: 'Inspectoratul de Poliție Vâlcea', county: 'Vâlcea', latitude: 45.1000, longitude: 24.3667),
    Station(id: '193', name: 'Poliția Locală Râmnicu Vâlcea', county: 'Vâlcea', latitude: 45.1000, longitude: 24.3667),
    Station(id: '194', name: 'Poliția Locală Drăgășani', county: 'Vâlcea', latitude: 44.6500, longitude: 24.2667),
    Station(id: '195', name: 'Poliția Locală Călimănești', county: 'Vâlcea', latitude: 45.2333, longitude: 24.3333),

    // ========== VASLUI ==========
    Station(id: '196', name: 'Inspectoratul de Poliție Vaslui', county: 'Vaslui', latitude: 46.6333, longitude: 27.7333),
    Station(id: '197', name: 'Poliția Locală Vaslui', county: 'Vaslui', latitude: 46.6333, longitude: 27.7333),
    Station(id: '198', name: 'Poliția Locală Bârlad', county: 'Vaslui', latitude: 46.2167, longitude: 27.6667),
    Station(id: '199', name: 'Poliția Locală Huși', county: 'Vaslui', latitude: 46.6833, longitude: 28.0500),
    Station(id: '200', name: 'Poliția Locală Negrești', county: 'Vaslui', latitude: 46.8333, longitude: 27.4333),

    // ========== VRANCEA ==========
    Station(id: '201', name: 'Inspectoratul de Poliție Vrancea', county: 'Vrancea', latitude: 45.8667, longitude: 27.1833),
    Station(id: '202', name: 'Poliția Locală Focșani', county: 'Vrancea', latitude: 45.7000, longitude: 27.1833),
    Station(id: '203', name: 'Poliția Locală Adjud', county: 'Vrancea', latitude: 46.1000, longitude: 27.1667),
    Station(id: '204', name: 'Poliția Locală Mărășești', county: 'Vrancea', latitude: 45.8833, longitude: 27.2167),
  ];
}



