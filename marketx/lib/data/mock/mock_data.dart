import '../models/investigation_model.dart';

class MockData {
  MockData._();

  static const List<StatMetric> overviewStats = [
    StatMetric(
      label: 'Products Investigated',
      value: '14,280+',
      changePercentage: '+18.4%',
      isPositive: true,
      subtitle: 'Analyzed across 12 E-commerce platforms',
    ),
    StatMetric(
      label: 'Evidence Signals',
      value: '1.8M+',
      changePercentage: '+24.1%',
      isPositive: true,
      subtitle: 'Customer experience datapoints',
    ),
    StatMetric(
      label: 'Product Relationships',
      value: '89,400+',
      changePercentage: '+12.7%',
      isPositive: true,
      subtitle: 'OEM & White-label matches identified',
    ),
    StatMetric(
      label: 'Demand Opportunities',
      value: '3,420+',
      changePercentage: '+31.0%',
      isPositive: true,
      subtitle: 'Unmet market needs mapped',
    ),
  ];

  static const List<InvestigationRecord> recentInvestigations = [
    InvestigationRecord(
      id: 'inv_101',
      query: 'Wireless Earbuds Under ₹3,000',
      category: 'Audio / Consumer Tech',
      date: 'Today, 02:45 PM',
      status: 'Verified',
      findingsCount: 42,
      claimGapScore: 7.8,
      ghostMatchesCount: 18,
      demandOpportunityLevel: 'High',
      summary:
          'High divergence in active noise cancellation claims versus real-world wind noise performance. 14 brands share identical Realtek audio chipsets.',
      keyFindings: [
        'ClaimGap: Battery life advertised as 40 hours is actually 22 hours under standard AAC codec playback.',
        'GhostMarket: 5 popular Indian D2C audio brands utilize the exact same ODM chassis from Dongguan Tech.',
        'DemandGhost: High customer complaint volume regarding uncomfortable silicone tips during workouts.',
      ],
      topRecommendation:
          'Opt for Brand-X Pro Gen 2 - offers true physical dynamic drivers and lower claim discrepancy ratio.',
    ),
    InvestigationRecord(
      id: 'inv_102',
      query: 'Budget Gaming Laptops',
      category: 'Computers & Hardware',
      date: 'Yesterday, 06:12 PM',
      status: 'Verified',
      findingsCount: 64,
      claimGapScore: 6.2,
      ghostMatchesCount: 9,
      demandOpportunityLevel: 'Critical',
      summary:
          'Thermal throttling claims verified against synthetic benchmarks. High user demand for lightweight power bricks.',
      keyFindings: [
        'ClaimGap: Display color accuracy advertised at 100% sRGB is measured at 62% sRGB on base models.',
        'GhostMarket: Cooling module supplier identical across 3 major budget laptop lines.',
        'DemandGhost: 78% of reviews request standard 100W USB-C Power Delivery charging support.',
      ],
      topRecommendation:
          'Nitro-X 15 (Ryzen 7 Edition) demonstrates true sustained thermal wattage without power drop.',
    ),
    InvestigationRecord(
      id: 'inv_103',
      query: 'Smart Watches',
      category: 'Wearable Tech',
      date: '28 Nov 2026',
      status: 'Completed',
      findingsCount: 38,
      claimGapScore: 8.4,
      ghostMatchesCount: 24,
      demandOpportunityLevel: 'High',
      summary:
          'Medical-grade sensor marketing claims vs consumer optical sensor precision gap. Major white-label clustering found.',
      keyFindings: [
        'ClaimGap: SpO2 continuous monitoring advertised, but only polls once every 30 minutes in ambient mode.',
        'GhostMarket: 12 sub-₹2,000 smartwatch models run modified variants of the same 3rd-party RTOS firmware.',
        'DemandGhost: Urgent demand for standalone offline GPS tracking without smartphone connection.',
      ],
      topRecommendation:
          'PulseFit Ultra offers verifiable dual-frequency GPS and transparent sensor accuracy specs.',
    ),
    InvestigationRecord(
      id: 'inv_104',
      query: 'Bluetooth Speakers',
      category: 'Personal Audio',
      date: '26 Nov 2026',
      status: 'Completed',
      findingsCount: 29,
      claimGapScore: 4.5,
      ghostMatchesCount: 11,
      demandOpportunityLevel: 'Medium',
      summary:
          'Waterproof IPX7 rating claims verified. Passive radiator bass response varies significantly across volume levels.',
      keyFindings: [
        'ClaimGap: 30W Peak Output advertised; RMS output limited to 14W continuous power.',
        'GhostMarket: Enclosure structural design licensed from same audio acoustic lab.',
        'DemandGhost: Customers strongly request customizable equalizer profiles stored on physical device memory.',
      ],
      topRecommendation:
          'SoundWave Blast 3 delivers true 20W RMS and accurate IP67 ingress testing validation.',
    ),
    InvestigationRecord(
      id: 'inv_105',
      query: 'Noise Cancelling Headphones',
      category: 'Premium Audio',
      date: '24 Nov 2026',
      status: 'Verified',
      findingsCount: 51,
      claimGapScore: 3.9,
      ghostMatchesCount: 6,
      demandOpportunityLevel: 'High',
      summary:
          'Strong correlation between brand marketing claims and actual acoustic performance. Minor microphone wind isolation gap.',
      keyFindings: [
        'ClaimGap: ANC isolation at 40dB verified for low frequencies, but upper midrange leakage exists.',
        'GhostMarket: High degree of proprietary driver engineering with minimal OEM overlap.',
        'DemandGhost: High user request for physical toggle buttons over capacitive touch controls.',
      ],
      topRecommendation:
          'AcousticMaster ANC 500 leads in natural transparency mode and mic clarity.',
    ),
    InvestigationRecord(
      id: 'inv_106',
      query: 'Organic Whey Protein',
      category: 'Health & Nutrition',
      date: '20 Nov 2026',
      status: 'Completed',
      findingsCount: 33,
      claimGapScore: 7.1,
      ghostMatchesCount: 15,
      demandOpportunityLevel: 'Critical',
      summary:
          'Protein content per scoop verified against independent lab test reports. Heavy amino spiking observed in 4 brands.',
      keyFindings: [
        'ClaimGap: "Zero Artificial Sweeteners" claim contradicted by presence of stevia extract disguised as natural flavor.',
        'GhostMarket: 6 fitness brands blend and package at the same contract manufacturing plant in Maharashtra.',
        'DemandGhost: Huge unserved demand for unflavored isolate with third-party heavy metal test certificates included per batch.',
      ],
      topRecommendation:
          'PureIsolate 100 provides batch-specific QR codes linking to certified lab test assays.',
    ),
  ];
}
