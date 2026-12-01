import '../models/claim_gap_model.dart';
import '../models/ghost_market_model.dart';
import '../models/demand_ghost_model.dart';
import '../models/recommendation_model.dart';
import '../models/product_model.dart';
import 'mock_products.dart';

class MockIntelligence {
  MockIntelligence._();

  static String _resolveDomainKey(Product product) {
    final id = product.id.toLowerCase();
    final cat = product.category.toLowerCase();
    final name = product.name.toLowerCase();
    if (id.contains('phone') ||
        cat.contains('phone') ||
        cat.contains('mobile') ||
        name.contains('phone') ||
        name.contains('galaxy') ||
        name.contains('iphone') ||
        name.contains('pixel') ||
        name.contains('s24') ||
        name.contains('5g')) {
      return 'smartphone';
    }
    if (id.contains('laptop') || cat.contains('computer') || name.contains('laptop') || name.contains('macbook')) {
      return 'laptop';
    }
    if (id.contains('smartwatch') || cat.contains('wearable') || name.contains('watch') || name.contains('band')) {
      return 'smartwatch';
    }
    if (id.contains('speaker') || cat.contains('personal audio') || name.contains('speaker') || name.contains('boom')) {
      return 'speaker';
    }
    return 'earbuds';
  }

  // ---------------------------------------------------------------------------
  // 1. CLAIMGAP DATASETS (PRODUCT-AWARE)
  // ---------------------------------------------------------------------------
  static ClaimGapAnalysis getClaimGapForProduct(Product product) {
    if (product.id == 'prod_earbuds_02') {
      return _soundPulseEarbudsClaimGap(product);
    }
    if (product.id == 'prod_laptop_02') {
      return _nitroLaptopClaimGap(product);
    }
    if (product.id == 'prod_smartwatch_02') {
      return _chronosWatchClaimGap(product);
    }
    if (product.id == 'prod_speaker_02') {
      return _audioCoreSpeakerClaimGap(product);
    }

    switch (_resolveDomainKey(product)) {
      case 'smartphone':
        return _smartphoneClaimGap(product);
      case 'laptop':
        return _vortexLaptopClaimGap(product);
      case 'smartwatch':
        return _pulseFitWatchClaimGap(product);
      case 'speaker':
        return _soundWaveSpeakerClaimGap(product);
      case 'earbuds':
      default:
        return _acousticBeatEarbudsClaimGap(product);
    }
  }

  static ClaimGapAnalysis _acousticBeatEarbudsClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 7.4,
      positivePercentage: 54.0,
      negativePercentage: 32.0,
      mixedPercentage: 14.0,
      commonComplaints: const [
        'Battery drains significantly faster when ANC is activated (18 hrs observed vs. 40 hrs claimed)',
        'Microphone picks up heavy background wind noise outdoors during phone calls',
        'Capacitive touch controls trigger accidentally during ear adjustment',
        'Silicone ear tips trigger canal discomfort after 45 minutes of continuous wear',
      ],
      appreciatedFeatures: const [
        'Strong deep bass output out of the box',
        'Fast Bluetooth 5.3 pairing with Android & iOS devices',
        'Compact USB-C charging case design',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_eb_01',
          originalClaim: 'Up to 40 Hours Total Playback Time',
          category: 'Battery & Power',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 420,
          contradictingCount: 1840,
          explanation:
              'Customer evidence and loop tests show 40 hours is only reached at 30% volume with ANC disabled. Under realistic 60% volume with ANC active, total playback drops to ~18–20 hours.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_eb_01',
              sourceName: 'Verified Buyer Battery Sample (N=850)',
              date: '24 Nov 2026',
              excerpt:
                  'Average continuous playback measured across verified buyers was 4.2 hours per charge for buds + 14 hours in case.',
              url: 'https://marketx.ai/evidence/ev_eb_01',
              sentiment: 'negative',
              isVerifiedFact: true,
            ),
            EvidenceSource(
              id: 'ev_eb_02',
              sourceName: 'Marketplace Review Benchmark Log',
              date: '18 Nov 2026',
              excerpt:
                  'Great sound quality, but battery runs out after 4 hours of daily office meetings with ANC on.',
              url: 'https://marketx.ai/evidence/ev_eb_02',
              sentiment: 'mixed',
              isVerifiedFact: false,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_eb_02',
          originalClaim: 'Advanced Active Noise Cancellation (ANC 28dB)',
          category: 'Acoustic Performance',
          status: ClaimEvaluationStatus.mixed,
          supportingCount: 1120,
          contradictingCount: 680,
          explanation:
              'ANC dampens low-frequency constant drone sounds (cabin/AC hum), but provides minimal attenuation for human voices and sharp mid-to-high frequency noises.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_eb_03',
              sourceName: 'Acoustic Lab Frequency Attenuation Assay',
              date: '12 Nov 2026',
              excerpt:
                  'Measured isolation shows 26dB reduction at 120Hz low frequencies, dropping to 6dB at 2kHz vocal frequencies.',
              url: 'https://marketx.ai/evidence/ev_eb_03',
              sentiment: 'mixed',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_eb_03',
          originalClaim: 'Quad-Mic Environmental Noise Cancellation for Clear Calls',
          category: 'Microphone & Calls',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 210,
          contradictingCount: 1450,
          explanation:
              'Outdoors in light wind, voice pickup degrades sharply and introduces digital compression artifacts.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_eb_04',
              sourceName: 'Customer Call Quality Synthesis',
              date: '08 Nov 2026',
              excerpt:
                  'Callers frequently report hearing background traffic louder than my voice when walking outdoors.',
              url: 'https://marketx.ai/evidence/ev_eb_04',
              sentiment: 'negative',
              isVerifiedFact: false,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_eb_04',
          originalClaim: 'IPX5 Sweat & Water Resistance Protection',
          category: 'Durability',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 1890,
          contradictingCount: 95,
          explanation:
              'Verification logs confirm reliable resistance against gym sweat and light rain without driver corrosion.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_eb_05',
              sourceName: 'Ingress Protection Verification Log',
              date: '02 Nov 2026',
              excerpt:
                  'Over 95% of intense workout feedback confirms long-term sweat resistance.',
              url: 'https://marketx.ai/evidence/ev_eb_05',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _soundPulseEarbudsClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 1.8,
      positivePercentage: 81.0,
      negativePercentage: 9.0,
      mixedPercentage: 10.0,
      commonComplaints: const [
        'Charging case is 4mm thicker than ultra-slim pocket competitors',
        'Default EQ slightly emphasizes sub-bass until adjusted in companion app',
      ],
      appreciatedFeatures: const [
        '32-hour playback claim closely matches real-world ANC-off endurance (~31 hrs)',
        'Dual MEMS beamforming mics isolate speech reliably in outdoor commutes',
        'Verified IPX7 waterproof seal survives accidental rain immersion',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_sp_01',
          originalClaim: '32 Hours Real-world Verified Battery Life',
          category: 'Battery & Power',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 3120,
          contradictingCount: 190,
          explanation:
              'Independent endurance testing records 7.1h per charge (buds) and 30.8h total with case at 60% volume.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_sp_01',
              sourceName: 'Consumer Battery Loop Assay (N=620)',
              date: '22 Nov 2026',
              excerpt:
                  'Achieved 30.8 hours combined playback with AAC codec and 60% listening volume.',
              url: 'https://marketx.ai/evidence/ev_sp_01',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_sp_02',
          originalClaim: 'Hybrid ANC 35dB + IPX7 Waterproof Rating',
          category: 'Acoustic & Durability',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 2890,
          contradictingCount: 210,
          explanation:
              'Submersion tests and commuter noise measurements align closely with advertised 35dB attenuation and IPX7 ingress spec.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_sp_02',
              sourceName: 'Acoustic & Ingress Bench Verification',
              date: '19 Nov 2026',
              excerpt:
                  'Passed 30-minute shallow immersion test and measured 33.4dB peak low-band cancellation.',
              url: 'https://marketx.ai/evidence/ev_sp_02',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _vortexLaptopClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 6.5,
      positivePercentage: 58.0,
      negativePercentage: 27.0,
      mixedPercentage: 15.0,
      commonComplaints: const [
        'Display color gamut measures ~62% sRGB despite "100% sRGB" marketing copy on base SKU',
        'GPU throttles from 75W peak to ~55W sustained after 12 minutes of gaming load',
        'Bulky 180W proprietary barrel brick with no USB-C Power Delivery fallback',
        'Fans exceed 52dBA under balanced performance profile',
      ],
      appreciatedFeatures: const [
        'Dual-channel 16GB DDR5 memory and Gen4 NVMe boot speed',
        'Easy bottom-panel access for secondary M.2 SSD upgrade',
        'Full-size RJ45 Ethernet and HDMI 2.1 port selection',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_lap_01',
          originalClaim: '15.6" FHD 144Hz 100% sRGB Color-Accurate Display',
          category: 'Display & Panel',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 195,
          contradictingCount: 840,
          explanation:
              'Colorimeter testing on retail units shows the base panel (BOE NV156FHM-N4K) covers 62.4% sRGB / 46% NTSC; 100% sRGB only ships on an unlisted higher-tier variant.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_lap_01',
              sourceName: 'Display Colorimeter Lab Report (SpyderX)',
              date: '25 Nov 2026',
              excerpt:
                  'Measured 62.4% sRGB coverage and 248 nits peak brightness on standard retail SKU.',
              url: 'https://marketx.ai/evidence/ev_lap_01',
              sentiment: 'negative',
              isVerifiedFact: true,
            ),
            EvidenceSource(
              id: 'ev_lap_02',
              sourceName: 'Creator Buyer Review Cluster',
              date: '19 Nov 2026',
              excerpt:
                  'Reds and greens look noticeably washed out for photo editing compared to external sRGB monitor.',
              url: 'https://marketx.ai/evidence/ev_lap_02',
              sentiment: 'negative',
              isVerifiedFact: false,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_lap_02',
          originalClaim: 'Sustained 75W NVIDIA RTX 3050 Gaming Graphics',
          category: 'Thermals & GPU Power',
          status: ClaimEvaluationStatus.mixed,
          supportingCount: 510,
          contradictingCount: 490,
          explanation:
              'RTX 3050 hits 75W in short bursts, then settles between 55W–62W during 30-minute stress loops as CPU+GPU share a single heatpipe bridge.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_lap_03',
              sourceName: '30-Minute FurMark + Cinebench Combined Telemetry',
              date: '14 Nov 2026',
              excerpt:
                  'Average GPU board power stabilized at 58W at 84°C core temperature in 25°C ambient room.',
              url: 'https://marketx.ai/evidence/ev_lap_03',
              sentiment: 'mixed',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_lap_03',
          originalClaim: 'Intel Core i5-12500H + 16GB DDR5 High-Speed Platform',
          category: 'CPU & Memory',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 1120,
          contradictingCount: 65,
          explanation:
              'CPU multi-core scores and dual-channel DDR5-4800 bandwidth match Intel reference expectations.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_lap_04',
              sourceName: 'Hardware Diagnostic Benchmark Log',
              date: '10 Nov 2026',
              excerpt:
                  'Confirmed dual-channel 2x8GB DDR5-4800 modules and 3,400 MB/s NVMe sequential read.',
              url: 'https://marketx.ai/evidence/ev_lap_04',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _nitroLaptopClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 2.1,
      positivePercentage: 84.0,
      negativePercentage: 8.0,
      mixedPercentage: 8.0,
      commonComplaints: const [
        'Chassis weighs 2.25 kg, slightly heavier than thin-and-light ultrabooks',
        'Pre-installed control center software requires manual update out of box',
      ],
      appreciatedFeatures: const [
        'True 99% sRGB 310-nit 144Hz panel verified across retail batches',
        'Sustained 95W RTX 3050 thermal ceiling with dual independent vapor-assisted fans',
        '100W USB-C Power Delivery works for travel without carrying the 200W brick',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_nx_01',
          originalClaim: '15.6" FHD 144Hz 99% sRGB Measured Display',
          category: 'Display & Panel',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 1490,
          contradictingCount: 45,
          explanation:
              'Colorimeter validation across multiple retail units confirms 98.7% sRGB and low Delta-E < 2.1.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_nx_01',
              sourceName: 'Independent Display Panel Audit',
              date: '21 Nov 2026',
              excerpt: '98.7% sRGB, 312 nits peak luminance, zero PWM flicker.',
              url: 'https://marketx.ai/evidence/ev_nx_01',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_nx_02',
          originalClaim: '95W Sustained GPU TGP + 100W USB-C PD Support',
          category: 'Thermals & Power',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 1380,
          contradictingCount: 70,
          explanation:
              'Sustained 92–95W GPU delivery verified over 45-minute workloads alongside 100W USB-C PD charging.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_nx_02',
              sourceName: 'Thermal & Power Delivery Verification',
              date: '16 Nov 2026',
              excerpt: 'Maintained 94W average TGP with 78°C GPU temperature and verified 100W GaN PD input.',
              url: 'https://marketx.ai/evidence/ev_nx_02',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _pulseFitWatchClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 8.4,
      positivePercentage: 41.0,
      negativePercentage: 44.0,
      mixedPercentage: 15.0,
      commonComplaints: const [
        'SpO2 "continuous" tracking only polls every 30 minutes and pauses during movement',
        'Advertised "Built-in Dual-band GPS" relies on phone Connected-GPS via Bluetooth',
        '10-day battery claim drops to 3.5 days when Always-On Display is enabled',
        'Companion app syncs inconsistently after iOS/Android background battery optimization',
      ],
      appreciatedFeatures: const [
        'Bright 1.96" AMOLED screen readable in sunlight',
        'Sturdy zinc alloy casing looks more expensive than sub-₹2,000 price',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_sw_01',
          originalClaim: 'Built-in Dual-band GPS Navigation',
          category: 'Location & Sensors',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 310,
          contradictingCount: 3420,
          explanation:
              'Teardown and field tests confirm no GNSS/GPS receiver IC on the PCB; outdoor run routes fail to record when smartphone is left behind.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_sw_01',
              sourceName: 'PCB Hardware Teardown & Field Run Test',
              date: '26 Nov 2026',
              excerpt:
                  'Mainboard contains BLE SoC and accelerometer only; distance tracking prompts for active phone Bluetooth.',
              url: 'https://marketx.ai/evidence/ev_sw_01',
              sentiment: 'negative',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_sw_02',
          originalClaim: 'Continuous Medical-Grade SpO2 & Heart Rate Monitoring',
          category: 'Health Biometrics',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 680,
          contradictingCount: 2890,
          explanation:
              'Polls every 30 minutes at rest; produces false readings on inanimate surfaces and shows ±18 BPM drift during HIIT workouts.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_sw_02',
              sourceName: 'Optical Sensor Accuracy Comparison vs. Chest Strap',
              date: '20 Nov 2026',
              excerpt:
                  'Heart rate diverges by 15–22 BPM above 140 BPM workout zones; not suitable for medical diagnostics.',
              url: 'https://marketx.ai/evidence/ev_sw_02',
              sentiment: 'negative',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_sw_03',
          originalClaim: '10 Days Battery Life + 1.96" AMOLED Display',
          category: 'Display & Battery',
          status: ClaimEvaluationStatus.mixed,
          supportingCount: 1950,
          contradictingCount: 1410,
          explanation:
              'AMOLED brightness and sharpness are well supported, while 10-day endurance only holds with AOD off and notifications disabled (3.5 days with AOD on).',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_sw_03',
              sourceName: 'Verified Buyer Endurance Logs',
              date: '15 Nov 2026',
              excerpt: 'Screen looks crisp outdoors, but Always-On Display drains battery in 3 to 4 days.',
              url: 'https://marketx.ai/evidence/ev_sw_03',
              sentiment: 'mixed',
              isVerifiedFact: false,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _chronosWatchClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 2.0,
      positivePercentage: 82.0,
      negativePercentage: 8.0,
      mixedPercentage: 10.0,
      commonComplaints: const [
        'Smaller 1.43" circular dial offers less text preview per notification than rectangular watches',
        'No third-party app store beyond built-in workout & Strava sync',
      ],
      appreciatedFeatures: const [
        'Standalone multi-GNSS chip locks satellites in ~18 seconds without phone',
        'Heart rate stays within ±3 BPM of Polar H10 chest strap during steady runs',
        'Reliable 5ATM swim tracking and 7-day real-world battery endurance',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_cw_01',
          originalClaim: 'Standalone Multi-GNSS Chip & 7-Day Battery',
          category: 'GPS & Endurance',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 2480,
          contradictingCount: 130,
          explanation:
              'Independent GPS track overlays match reference Garmin traces within 4 meters; 7-day mixed usage verified.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_cw_01',
              sourceName: '5K Outdoor GNSS Route Benchmark',
              date: '23 Nov 2026',
              excerpt: 'Recorded 5.01 km vs. 5.00 km reference track without smartphone pairing.',
              url: 'https://marketx.ai/evidence/ev_cw_01',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _soundWaveSpeakerClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 4.5,
      positivePercentage: 65.0,
      negativePercentage: 21.0,
      mixedPercentage: 14.0,
      commonComplaints: const [
        '30W "Peak Output" translates to 14W continuous RMS with bass roll-off above 80% volume',
        '24-hour battery claim drops to ~11 hours at 75% outdoor listening volume',
        'No onboard EQ presets saved on hardware; resets to default on power cycle',
      ],
      appreciatedFeatures: const [
        'Rugged rubberized chassis and reliable IPX7 water resistance',
        'Stable Bluetooth 5.2 TWS stereo pairing between two units',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_spk_01',
          originalClaim: '30W Peak Acoustic Output Power',
          category: 'Acoustic Output',
          status: ClaimEvaluationStatus.contradicted,
          supportingCount: 410,
          contradictingCount: 1120,
          explanation:
              'Bench audio analyzer measures 14.2W continuous RMS output; DSP limiter compresses low-end frequencies past 80% volume.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_spk_01',
              sourceName: 'Audio Precision Bench Output Assay',
              date: '22 Nov 2026',
              excerpt:
                  'Continuous RMS power measured at 14.2W (1% THD); 30W figure reflects brief sub-second peak burst.',
              url: 'https://marketx.ai/evidence/ev_spk_01',
              sentiment: 'negative',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_spk_02',
          originalClaim: '24 Hours Playback Endurance',
          category: 'Battery & Power',
          status: ClaimEvaluationStatus.mixed,
          supportingCount: 820,
          contradictingCount: 640,
          explanation:
              'Reaches ~21 hours at 40% indoor background volume, but averages 11–12 hours outdoors at 75% volume.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_spk_02',
              sourceName: 'Customer Endurance Feedback Log',
              date: '17 Nov 2026',
              excerpt: 'Lasts all weekend indoors at moderate volume, half as long at pool parties.',
              url: 'https://marketx.ai/evidence/ev_spk_02',
              sentiment: 'mixed',
              isVerifiedFact: false,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_spk_03',
          originalClaim: 'IPX7 Submersible Waterproof Housing',
          category: 'Durability',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 1640,
          contradictingCount: 55,
          explanation:
              'Port flap seal and passive radiator gaskets withstand 1-meter splash/submersion conditions cleanly.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_spk_03',
              sourceName: 'Water Resistance Buyer Verification',
              date: '11 Nov 2026',
              excerpt: 'Survived poolside splashes and heavy rain without muffled drivers.',
              url: 'https://marketx.ai/evidence/ev_spk_03',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _audioCoreSpeakerClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 1.9,
      positivePercentage: 83.0,
      negativePercentage: 8.0,
      mixedPercentage: 9.0,
      commonComplaints: const [
        'Slightly heavier 680g body due to larger dual-cell 5200mAh battery',
        'No 3.5mm AUX jack (USB-C audio + Bluetooth 5.3 only)',
      ],
      appreciatedFeatures: const [
        'Verified 25W continuous RMS output with clean bass down to 58Hz',
        'Custom EQ profiles persist directly in onboard DSP flash memory',
        'IP67 dustproof + waterproof sealing for beach & trail use',
      ],
      claims: const [
        ClaimFinding(
          id: 'claim_ac_01',
          originalClaim: '25W Continuous RMS Verified + Hardware EQ Memory',
          category: 'Acoustic Performance',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 2150,
          contradictingCount: 95,
          explanation:
              'Bench output verifies 24.8W continuous RMS at <1% distortion; onboard EQ modes persist across power cycles.',
          evidenceSources: [
            EvidenceSource(
              id: 'ev_ac_01',
              sourceName: 'Acoustic Bench Verification Report',
              date: '20 Nov 2026',
              excerpt: '24.8W RMS sustained output with minimal compression at 90% volume.',
              url: 'https://marketx.ai/evidence/ev_ac_01',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  static ClaimGapAnalysis _smartphoneClaimGap(Product product) {
    return ClaimGapAnalysis(
      productId: product.id,
      overallScore: 3.8,
      positivePercentage: 68.0,
      negativePercentage: 20.0,
      mixedPercentage: 12.0,
      commonComplaints: const [
        '5G battery drain is ~25% faster than 4G LTE mode',
        'Wall charger brick is not included in the retail box',
        'Slight camera lens flare when recording 4K video directly into sunlight',
      ],
      appreciatedFeatures: const [
        'Vivid 120Hz LTPO AMOLED display with excellent outdoor peak brightness',
        'Fast benchmark performance & smooth OS multi-tasking',
        'Reliable IP68 water submersion protection',
      ],
      claims: [
        ClaimFinding(
          id: 'claim_ph_01',
          originalClaim: 'All-Day 24+ Hours Playback & 5G Connectivity',
          category: 'Battery & Power',
          status: ClaimEvaluationStatus.mixed,
          supportingCount: 1820,
          contradictingCount: 940,
          explanation:
              'Battery lasts ~16-18 hours under active 5G network streaming and 120Hz display, but achieves 24+ hours in Wi-Fi balanced mode.',
          evidenceSources: const [
            EvidenceSource(
              id: 'ev_ph_01',
              sourceName: 'Smartphone Battery Loop Benchmark (N=1200)',
              date: '28 Nov 2026',
              excerpt:
                  'Recorded 16.8 hours continuous video playback over 5G cellular data.',
              url: 'https://marketx.ai/evidence/ev_ph_01',
              sentiment: 'mixed',
              isVerifiedFact: true,
            ),
          ],
        ),
        ClaimFinding(
          id: 'claim_ph_02',
          originalClaim: 'IP68 Water & Dust Submersion Protection (Up to 6m for 30 min)',
          category: 'Build & Durability',
          status: ClaimEvaluationStatus.supported,
          supportingCount: 2450,
          contradictingCount: 80,
          explanation:
              'Ingress testing and user logs confirm reliable water sealing during freshwater submersion.',
          evidenceSources: const [
            EvidenceSource(
              id: 'ev_ph_02',
              sourceName: 'Ingress Protection Verification Log',
              date: '20 Nov 2026',
              excerpt: 'Passed 30-minute 6-meter freshwater pressure test cleanly.',
              url: 'https://marketx.ai/evidence/ev_ph_02',
              sentiment: 'positive',
              isVerifiedFact: true,
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. GHOSTMARKET DATASETS (PRODUCT-AWARE, EVIDENCE-GROUNDED OEM CLAIMS)
  // ---------------------------------------------------------------------------
  static GhostMarketAnalysis getGhostMarketForProduct(Product product) {
    switch (_resolveDomainKey(product)) {
      case 'smartphone':
        return _smartphoneGhostMarket(product);
      case 'laptop':
        return _laptopGhostMarket(product);
      case 'smartwatch':
        return _smartwatchGhostMarket(product);
      case 'speaker':
        return _speakerGhostMarket(product);
      case 'earbuds':
      default:
        return _earbudsGhostMarket(product);
    }
  }

  static GhostMarketAnalysis _smartphoneGhostMarket(Product product) {
    final targetName = product.name.contains('Samsung') ? 'iPhone 16 Pro' : 'Samsung Galaxy S24 5G 256GB';
    final targetBrand = product.name.contains('Samsung') ? 'Apple' : 'Samsung';

    return GhostMarketAnalysis(
      productId: product.id,
      centralModelNumber: product.modelNumber,
      relationships: [
        ProductRelationship(
          id: 'rel_ph_01',
          targetProductId: 'target_ph_01',
          targetProductName: targetName,
          targetBrand: targetBrand,
          targetPrice: '₹79,999',
          targetImageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
          type: RelationshipType.specificationSimilarity,
          similarityScore: 88.5,
          matchingReasons: const [
            'Direct flagship smartphone competitor in display refresh rate, 5G modem, and multi-camera optics',
            'Independent SoC platforms (Snapdragon / Exynos vs. Apple A-series silicon)',
          ],
          oemManufacturerInfo: 'Independent flagship hardware platform (no shared OEM contract)',
          targetSpecs: const {
            'Display': '120Hz LTPO OLED',
            'SoC': 'Flagship 3nm/4nm Processor',
            'Camera': '50MP Triple Camera System',
            'Storage': '256GB NVMe/UFS 4.0',
          },
        ),
      ],
    );
  }

  static GhostMarketAnalysis _earbudsGhostMarket(Product product) {
    if (product.id == 'prod_earbuds_02') {
      return GhostMarketAnalysis(
        productId: product.id,
        centralModelNumber: product.modelNumber,
        relationships: const [
          ProductRelationship(
            id: 'rel_eb2_01',
            targetProductId: 'prod_earbuds_01',
            targetProductName: 'AcousticBeat AirPro TWS',
            targetBrand: 'AcousticBeat',
            targetPrice: '₹2,499',
            targetImageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400',
            type: RelationshipType.specificationSimilarity,
            similarityScore: 76.5,
            matchingReasons: [
              'Comparable Bluetooth 5.3 TWS form factor and USB-C charging topology',
              'Differs in driver hardware (12mm Titanium vs. 10mm standard dynamic) and IPX7 sealing',
            ],
            oemManufacturerInfo:
                'Distinct hardware platform — no shared ODM PCB or BIS registration evidence found',
            targetSpecs: {
              'Driver': '10mm Dynamic',
              'Battery': '18h Verified (40h Claimed)',
              'Ingress': 'IPX5',
            },
          ),
          ProductRelationship(
            id: 'rel_eb2_02',
            targetProductId: 'target_eb2_02',
            targetProductName: 'StudioWave Neo ANC',
            targetBrand: 'StudioWave',
            targetPrice: '₹2,999',
            targetImageUrl: 'https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=400',
            type: RelationshipType.possibleRelationship,
            similarityScore: 71.2,
            matchingReasons: [
              'Similar dual-MEMS beamforming mic placement and 35dB Hybrid ANC spec sheet',
              'Matching 500mAh charging case capacity and fast-charge timing curve',
            ],
            oemManufacturerInfo:
                'Unverified OEM link (insufficient regulatory filing evidence — spec overlap only)',
            targetSpecs: {
              'Driver': '12mm Composite',
              'Battery': '30h Verified',
              'ANC': 'Hybrid 35dB',
            },
          ),
        ],
      );
    }

    return GhostMarketAnalysis(
      productId: product.id,
      centralModelNumber: product.modelNumber,
      relationships: const [
        ProductRelationship(
          id: 'rel_eb_01',
          targetProductId: 'target_eb_01',
          targetProductName: 'AudioBeats X10 TWS',
          targetBrand: 'AudioBeats D2C',
          targetPrice: '₹1,999',
          targetImageUrl: 'https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=400',
          type: RelationshipType.exactMatch,
          similarityScore: 96.4,
          matchingReasons: [
            'Identical BIS R-41208912 hardware certification model code and charging case dimensions (58.2 x 47.0 x 24.5 mm)',
            'Teardown confirms identical Realtek RTL8763B Bluetooth 5.3 SoC and 10mm Part #ST-D10 driver PCB',
            'Shared firmware OTA signature string observed in companion app APK manifest',
          ],
          oemManufacturerInfo:
              'Verified via BIS filing & teardown: Dongguan SoundTech Electronics (ODM Ref: ST-8902)',
          targetSpecs: {
            'Driver': '10mm Dynamic (#ST-D10)',
            'Battery': '400mAh Case / 40mAh Buds',
            'SoC': 'Realtek RTL8763B',
          },
        ),
        ProductRelationship(
          id: 'rel_eb_02',
          targetProductId: 'target_eb_02',
          targetProductName: 'RhythmPods Pro 2',
          targetBrand: 'RhythmGear',
          targetPrice: '₹2,199',
          targetImageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400',
          type: RelationshipType.specificationSimilarity,
          similarityScore: 88.2,
          matchingReasons: [
            'Identical stem geometry, optical in-ear sensor window, and silicone tip mold',
            'Matching 28dB single-feedforward ANC curve and 380mAh battery cell spec',
          ],
          oemManufacturerInfo:
              'Unverified factory identity (shared enclosure mold & battery cell spec observed; no direct BIS match)',
          targetSpecs: {
            'Driver': '10mm Dynamic Driver',
            'Battery': '380mAh Case',
            'Codec': 'SBC / AAC',
          },
        ),
        ProductRelationship(
          id: 'rel_eb_03',
          targetProductId: 'target_eb_03',
          targetProductName: 'SonicBlast Air True',
          targetBrand: 'SonicTech',
          targetPrice: '₹2,899',
          targetImageUrl: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=400',
          type: RelationshipType.possibleRelationship,
          similarityScore: 74.0,
          matchingReasons: [
            'Equivalent frequency response curve from 100Hz to 8kHz',
            'Similar hinge latch profile on charging case lid',
          ],
          oemManufacturerInfo:
              'Insufficient evidence for shared OEM claim — acoustic & hinge resemblance only',
          targetSpecs: {
            'Driver': '10.2mm Graphene Driver',
            'Battery': '450mAh Case',
            'ANC': 'Digital ANC 25dB',
          },
        ),
      ],
    );
  }

  static GhostMarketAnalysis _laptopGhostMarket(Product product) {
    return GhostMarketAnalysis(
      productId: product.id,
      centralModelNumber: product.modelNumber,
      relationships: [
        const ProductRelationship(
          id: 'rel_lap_01',
          targetProductId: 'target_lap_01',
          targetProductName: 'ApexBook Gaming G5',
          targetBrand: 'ApexCompute',
          targetPrice: '₹55,990',
          targetImageUrl: 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=400',
          type: RelationshipType.exactMatch,
          similarityScore: 95.1,
          matchingReasons: [
            'Identical Tongfang GK5NP5O barebone chassis tooling, exhaust vent cutout, and 57Wh 3-cell battery pack',
            'Shared BIOS EC firmware version prefix and dual-fan single-heatpipe thermal module',
            'Same BOE NV156FHM-N4K 62% sRGB 144Hz eDP display panel ID reported in EDID logs',
          ],
          oemManufacturerInfo:
              'Verified via chassis part code & EDID/BIOS logs: Tongfang ODM Platform (GK5N Series)',
          targetSpecs: {
            'Platform': 'Tongfang GK5N Barebone',
            'GPU TGP': 'RTX 3050 (75W Peak)',
            'Panel': 'BOE NV156FHM-N4K',
          },
        ),
        const ProductRelationship(
          id: 'rel_lap_02',
          targetProductId: 'target_lap_02',
          targetProductName: 'StrikePro 15 Essential',
          targetBrand: 'StrikeTech',
          targetPrice: '₹59,490',
          targetImageUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=400',
          type: RelationshipType.specificationSimilarity,
          similarityScore: 86.4,
          matchingReasons: [
            'Identical Intel Core i5-12500H + RTX 3050 75W power budget and 180W Chicony barrel charger',
            'Matching I/O port layout on left/rear edges with 2x SO-DIMM DDR5 slots',
          ],
          oemManufacturerInfo:
              'No confirmed shared ODM contract — specification & power-delivery parity observed',
          targetSpecs: {
            'CPU': 'Intel Core i5-12500H',
            'GPU TGP': 'RTX 3050 (75W)',
            'Memory': '16GB DDR5-4800',
          },
        ),
        ProductRelationship(
          id: 'rel_lap_03',
          targetProductId: product.id == 'prod_laptop_02' ? 'prod_laptop_01' : 'prod_laptop_02',
          targetProductName: product.id == 'prod_laptop_02'
              ? 'Vortex G15 Gaming Laptop'
              : 'Nitro-X 15 (Ryzen 7 Edition)',
          targetBrand: product.id == 'prod_laptop_02' ? 'VortexTech' : 'NitroCore',
          targetPrice: product.id == 'prod_laptop_02' ? '₹58,990' : '₹62,490',
          targetImageUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=400',
          type: RelationshipType.possibleRelationship,
          similarityScore: 72.8,
          matchingReasons: [
            'Competes in the same 15.6" RTX 3050 144Hz entry gaming tier',
            'Differs significantly in thermal design (dual independent fans vs. shared bridge) and panel sRGB coverage',
          ],
          oemManufacturerInfo:
              'Independent thermal & display design — no shared barebone chassis evidence',
          targetSpecs: product.id == 'prod_laptop_02'
              ? const {
                  'Platform': 'i5-12500H / 75W Peak',
                  'Panel': '62% sRGB Measured',
                  'Charging': '180W Barrel Only',
                }
              : const {
                  'Platform': 'Ryzen 7 7735HS / 95W',
                  'Panel': '99% sRGB Measured',
                  'Charging': '200W + 100W USB-C PD',
                },
        ),
      ],
    );
  }

  static GhostMarketAnalysis _smartwatchGhostMarket(Product product) {
    return GhostMarketAnalysis(
      productId: product.id,
      centralModelNumber: product.modelNumber,
      relationships: [
        const ProductRelationship(
          id: 'rel_sw_01',
          targetProductId: 'target_sw_01',
          targetProductName: 'VitalBand Pro Max',
          targetBrand: 'VitalFit',
          targetPrice: '₹1,799',
          targetImageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400',
          type: RelationshipType.exactMatch,
          similarityScore: 97.2,
          matchingReasons: [
            'Identical Bluetooth MAC OUI vendor prefix and DaFit/FitCloudPro companion app UUID services',
            '100% matching 1.96" rectangular zinc-alloy frame, rotating crown placement, and 2-pin pogo magnetic charger spacing',
            'Same RTOS firmware build string reported in user diagnostic screenshots',
          ],
          oemManufacturerInfo:
              'Verified via BLE GATT UUIDs & pogo-pin chassis teardown: Shenzhen FitCore Solution Platform',
          targetSpecs: {
            'SoC': 'Realtek 8763EWE',
            'Display': '1.96" AMOLED',
            'Firmware': 'RTOS FitCloud Variant',
          },
        ),
        const ProductRelationship(
          id: 'rel_sw_02',
          targetProductId: 'target_sw_02',
          targetProductName: 'GlanceWatch Ultra HD',
          targetBrand: 'GlanceLife',
          targetPrice: '₹2,199',
          targetImageUrl: 'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400',
          type: RelationshipType.specificationSimilarity,
          similarityScore: 89.0,
          matchingReasons: [
            'Shares identical 240mAh Li-Po cell capacity and green/red dual-LED optical sensor window',
            'Uses identical Connected-GPS smartphone relay architecture without onboard GNSS chip',
          ],
          oemManufacturerInfo:
              'Unverified OEM contract — identical sensor window & BLE relay stack observed',
          targetSpecs: {
            'GPS': 'Phone Relay Only',
            'Battery': '240mAh',
            'Strap': '22mm Quick-Release',
          },
        ),
        ProductRelationship(
          id: 'rel_sw_03',
          targetProductId:
              product.id == 'prod_smartwatch_02' ? 'prod_smartwatch_01' : 'prod_smartwatch_02',
          targetProductName: product.id == 'prod_smartwatch_02'
              ? 'PulseFit Ultra Smartwatch'
              : 'Chronos Active S2',
          targetBrand: product.id == 'prod_smartwatch_02' ? 'PulseFit' : 'ChronosWear',
          targetPrice: product.id == 'prod_smartwatch_02' ? '₹1,999' : '₹2,699',
          targetImageUrl: 'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=400',
          type: RelationshipType.insufficientEvidence,
          similarityScore: 54.0,
          matchingReasons: [
            'Competes in budget AMOLED fitness smartwatch segment',
            'Separate hardware architecture: standalone multi-GNSS IC vs. phone-relayed BLE',
          ],
          oemManufacturerInfo:
              'No shared OEM relationship — distinct GNSS hardware and firmware ecosystem',
          targetSpecs: product.id == 'prod_smartwatch_02'
              ? const {
                  'GPS': 'Phone Relay Only',
                  'Water Rating': 'IP68 Splash',
                  'Frame': 'Zinc Alloy',
                }
              : const {
                  'GPS': 'Standalone Multi-GNSS',
                  'Water Rating': '5ATM Swim-Proof',
                  'Frame': 'Aluminum',
                },
        ),
      ],
    );
  }

  static GhostMarketAnalysis _speakerGhostMarket(Product product) {
    return GhostMarketAnalysis(
      productId: product.id,
      centralModelNumber: product.modelNumber,
      relationships: [
        const ProductRelationship(
          id: 'rel_spk_01',
          targetProductId: 'target_spk_01',
          targetProductName: 'BassDrum Pulse 30',
          targetBrand: 'BassDrum Audio',
          targetPrice: '₹2,999',
          targetImageUrl: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=400',
          type: RelationshipType.exactMatch,
          similarityScore: 94.8,
          matchingReasons: [
            'Identical cylindrical acoustic grille weave, dual side passive radiator stampings, and recessed button strip',
            'Teardown confirms identical dual 45mm 4-ohm drivers and Actions ATS2853 Bluetooth 5.2 DSP board',
            'Matching USB-C charging port + rubber flap mold dimensions',
          ],
          oemManufacturerInfo:
              'Verified via PCB silkscreen & acoustic shell teardown: Huizhou SoundLink Acoustics',
          targetSpecs: {
            'DSP Board': 'Actions ATS2853',
            'Drivers': 'Dual 45mm Full-Range',
            'RMS Power': '14.2W Continuous',
          },
        ),
        const ProductRelationship(
          id: 'rel_spk_02',
          targetProductId: 'target_spk_02',
          targetProductName: 'TrailSound Outdoor 25',
          targetBrand: 'TrailSound',
          targetPrice: '₹3,499',
          targetImageUrl: 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400',
          type: RelationshipType.specificationSimilarity,
          similarityScore: 85.6,
          matchingReasons: [
            'Similar IPX7/IP67 acoustic mesh barrier and dual passive radiator bass layout',
            'Comparable TWS wireless stereo pairing protocol',
          ],
          oemManufacturerInfo:
              'Unverified OEM link — acoustic topology similarity only without board teardown confirmation',
          targetSpecs: {
            'Bluetooth': 'v5.2 + TWS',
            'Battery': '3600mAh',
            'Ingress': 'IPX7',
          },
        ),
        ProductRelationship(
          id: 'rel_spk_03',
          targetProductId:
              product.id == 'prod_speaker_02' ? 'prod_speaker_01' : 'prod_speaker_02',
          targetProductName: product.id == 'prod_speaker_02'
              ? 'SoundWave Blast 30W'
              : 'AudioCore Boom 25 RMS',
          targetBrand: product.id == 'prod_speaker_02' ? 'SoundWave' : 'AudioCore',
          targetPrice: product.id == 'prod_speaker_02' ? '₹3,299' : '₹3,699',
          targetImageUrl: 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400',
          type: RelationshipType.possibleRelationship,
          similarityScore: 73.5,
          matchingReasons: [
            'Same ₹3,000–₹3,700 rugged portable Bluetooth speaker tier',
            'AudioCore uses larger 5200mAh cell and persistent onboard EQ flash absent on SoundWave',
          ],
          oemManufacturerInfo:
              'No confirmed shared manufacturer — distinct amplifier & battery enclosure',
          targetSpecs: product.id == 'prod_speaker_02'
              ? const {
                  'Output': '14.2W RMS (30W Peak)',
                  'EQ Memory': 'None',
                  'Ingress': 'IPX7',
                }
              : const {
                  'Output': '25W RMS Verified',
                  'EQ Memory': 'Onboard Flash Presets',
                  'Ingress': 'IP67',
                },
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. DEMANDGHOST DATASETS (CATEGORY, PROBLEM, LOCATION & EMPTY-INPUT AWARE)
  // ---------------------------------------------------------------------------
  static DemandGhostAnalysis getDemandGhostForCategory(String category) {
    return getDemandGhostForQuery(category: category);
  }

  static DemandGhostAnalysis getDemandGhostForQuery({
    String category = '',
    String problem = '',
    String location = '',
  }) {
    final cleanCategory = category.trim();
    final cleanProblem = problem.trim();
    final cleanLocation = location.trim();

    final base = _selectDemandDataset(
      category: cleanCategory.toLowerCase(),
      problem: cleanProblem.toLowerCase(),
    );

    final filtered = _applyProblemFilter(
      base: base,
      problemQuery: cleanProblem,
      categoryLabel: cleanCategory.isEmpty ? base.category : cleanCategory,
      locationQuery: cleanLocation,
    );

    return filtered;
  }

  static DemandGhostAnalysis _selectDemandDataset({
    required String category,
    required String problem,
  }) {
    final combined = '$category $problem';

    if (category.isEmpty && problem.isEmpty) {
      return _crossCategoryDemandDataset();
    }
    if (combined.contains('laptop') ||
        combined.contains('computer') ||
        combined.contains('thermal') ||
        combined.contains('throttle') ||
        combined.contains('srgb') ||
        combined.contains('display') ||
        combined.contains('usb-c') ||
        combined.contains('charger') ||
        combined.contains('gpu')) {
      return _laptopDemandDataset();
    }
    if (combined.contains('watch') ||
        combined.contains('wearable') ||
        combined.contains('gps') ||
        combined.contains('spo2') ||
        combined.contains('heart') ||
        combined.contains('fitness') ||
        combined.contains('sensor')) {
      return _smartwatchDemandDataset();
    }
    if (combined.contains('speaker') ||
        combined.contains('rms') ||
        combined.contains('equalizer') ||
        combined.contains('eq') ||
        combined.contains('bass') ||
        combined.contains('personal audio')) {
      return _speakerDemandDataset();
    }
    if (combined.contains('earbud') ||
        combined.contains('tws') ||
        combined.contains('audio') ||
        combined.contains('headphone') ||
        combined.contains('wind') ||
        combined.contains('mic') ||
        combined.contains('anc') ||
        combined.contains('battery') ||
        combined.contains('multipoint')) {
      return _earbudsDemandDataset();
    }

    // Unknown custom category with no domain keywords -> return cross-category neutral insights
    return _crossCategoryDemandDataset(customCategory: category.isEmpty ? null : category);
  }

  static DemandGhostAnalysis _applyProblemFilter({
    required DemandGhostAnalysis base,
    required String problemQuery,
    required String categoryLabel,
    required String locationQuery,
  }) {
    final normalizedProblem = problemQuery.toLowerCase();
    final tokens = normalizedProblem
        .split(RegExp(r'[\s,&/]+'))
        .where((t) => t.length >= 3)
        .toList();

    List<String> filterStrings(List<String> items) {
      if (tokens.isEmpty) return items;
      final matched = items
          .where((item) => tokens.any((t) => item.toLowerCase().contains(t)))
          .toList();
      return matched.isNotEmpty ? matched : items;
    }

    List<DemandCluster> clusters = base.clusters;
    List<DemandSignal> opportunities = base.opportunities;
    bool exactProblemMatched = true;

    if (tokens.isNotEmpty) {
      final matchedClusters = base.clusters.where((c) {
        final hay =
            '${c.clusterName} ${c.explanation} ${c.category} ${c.exampleRequests.join(' ')}'
                .toLowerCase();
        return tokens.any((t) => hay.contains(t));
      }).toList();

      final matchedOpps = base.opportunities.where((o) {
        final hay =
            '${o.title} ${o.problemDescription} ${o.customerNeed} ${o.potentialSolution} ${o.category}'
                .toLowerCase();
        return tokens.any((t) => hay.contains(t));
      }).toList();

      if (matchedClusters.isNotEmpty) {
        clusters = matchedClusters;
      } else {
        exactProblemMatched = false;
      }
      if (matchedOpps.isNotEmpty) {
        opportunities = matchedOpps;
      } else {
        exactProblemMatched = false;
      }
    }

    final summaryParts = <String>[];
    if (problemQuery.isNotEmpty) {
      summaryParts.add(
        exactProblemMatched
            ? 'Filtered by problem signal: "$problemQuery"'
            : 'No exact signal match for "$problemQuery" — showing closest signals in $categoryLabel',
      );
    }
    if (locationQuery.isNotEmpty) {
      summaryParts.add(
        'Region input "$locationQuery" recorded (corpus reflects cross-market reviews; no unverified regional demand claims added)',
      );
    }

    return DemandGhostAnalysis(
      category: categoryLabel,
      problemQuery: problemQuery,
      locationQuery: locationQuery,
      filterSummary: summaryParts.isEmpty ? null : summaryParts.join(' • '),
      recurringProblems: filterStrings(base.recurringProblems),
      requestedFeatures: filterStrings(base.requestedFeatures),
      unmetNeeds: filterStrings(base.unmetNeeds),
      existingLimitations: filterStrings(base.existingLimitations),
      opportunities: opportunities,
      clusters: clusters,
    );
  }

  static DemandGhostAnalysis _earbudsDemandDataset() {
    return const DemandGhostAnalysis(
      category: 'Consumer Audio & Earbuds',
      recurringProblems: [
        'Earbud silicone tips cause ear canal fatigue after 45 minutes of continuous wear',
        'Severe microphone wind noise compression during outdoor phone calls',
        'Battery degradation dropping capacity rapidly under daily ANC usage',
        'Accidental capacitive touch triggers instead of reliable physical controls',
      ],
      requestedFeatures: [
        'True multipoint Bluetooth connection (simultaneous laptop + smartphone pairing)',
        'Replaceable memory foam ear tips bundled in the box',
        'Tactile pinch/button controls instead of hyper-sensitive touch pads',
        '80% battery health charge-limit toggle for multi-year longevity',
      ],
      unmetNeeds: [
        'Sub-₹3,000 TWS earbuds with verified wind-isolated call microphones',
        'Transparent battery endurance rating tested with ANC enabled',
        'Breathable ergonomic fit options for all-day remote work calls',
      ],
      existingLimitations: [
        'Marketing claims overstating real-world ANC-on battery duration by 40–50%',
        'Widespread white-label rebadging across budget D2C audio brands',
      ],
      clusters: [
        DemandCluster(
          id: 'cluster_eb_01',
          clusterName: 'Outdoor Wind Call Clarity Deficit',
          explanation:
              'High customer dissatisfaction across 1,840+ reviews regarding microphone distortion and wind noise during outdoor walking or commuting.',
          sourceCount: 1840,
          exampleRequests: [
            'Need earbuds that actually isolate my voice when walking near traffic',
            'Wind noise completely muffles my voice during Zoom calls outside',
          ],
          category: 'Microphone & Acoustic DSP',
        ),
        DemandCluster(
          id: 'cluster_eb_02',
          clusterName: 'True Multipoint Connectivity Gap',
          explanation:
              'Remote workers repeatedly ask for seamless simultaneous switching between work laptops and mobile phones without manual unpairing.',
          sourceCount: 1420,
          exampleRequests: [
            'Why can budget earbuds not stay connected to both my laptop and phone?',
            'Manual Bluetooth switching every time a call rings is frustrating',
          ],
          category: 'Bluetooth & Connectivity',
        ),
        DemandCluster(
          id: 'cluster_eb_03',
          clusterName: 'Battery Honesty & Comfort Fatigue',
          explanation:
              'Users report silicone pressure pain after 45 minutes and sharp runtime drop when ANC is active.',
          sourceCount: 960,
          exampleRequests: [
            'Silicone tips hurt my ears after 30 minutes of meetings',
            'Give real ANC-on battery hours instead of 40h lab numbers at 20% volume',
          ],
          category: 'Battery & Ergonomics',
        ),
      ],
      opportunities: [
        DemandSignal(
          id: 'opp_eb_01',
          title: 'Sub-₹3,000 Wind-Isolated Dual-Beamforming TWS',
          category: 'Consumer Audio Innovation',
          problemDescription:
              'Current budget TWS earbuds rely on exposed single omnidirectional mics with weak DSP that breaks down in outdoor wind.',
          customerNeed:
              'Clear voice calls outdoors without ambient traffic noise corruption.',
          potentialSolution:
              'Integrate dual-beamforming MEMS microphones with physical wind-deflector mesh acoustic channels.',
          opportunityLevel: 'Critical',
          sourceCount: 2450,
          exampleQuotes: [
            '"I would gladly pay ₹500 more for earbuds that actually work for phone calls outdoors."',
            '"Microphone quality is the single biggest disappointment in sub-₹3k TWS earbuds today."',
          ],
        ),
        DemandSignal(
          id: 'opp_eb_02',
          title: 'Seamless Dual-Device Multipoint Audio Switcher',
          category: 'Productivity Hardware',
          problemDescription:
              'Users must manually unpair Bluetooth when moving between a laptop call and a smartphone call.',
          customerNeed:
              'Automatic dual-host audio handoff in budget TWS.',
          potentialSolution:
              'Enable dual-stack Bluetooth 5.3 multipoint firmware out of the box.',
          opportunityLevel: 'High',
          sourceCount: 1890,
          exampleQuotes: [
            '"If a budget brand offers true multipoint, it will win the work-from-home crowd."',
          ],
        ),
      ],
    );
  }

  static DemandGhostAnalysis _laptopDemandDataset() {
    return const DemandGhostAnalysis(
      category: 'Computers & Gaming Laptops',
      recurringProblems: [
        'Thermal throttling dropping sustained GPU wattage after 10–15 minutes of load',
        'Dim 62% sRGB displays marketed vaguely as "gaming vivid" panels',
        'Heavy proprietary 180W–230W power bricks with zero USB-C Power Delivery charging',
        'Loud fan whine above 50dBA even during light productivity tasks',
      ],
      requestedFeatures: [
        '100W USB-C Power Delivery charging support for commuting without the heavy brick',
        'Minimum 95–100% sRGB factory-calibrated IPS panels in the sub-₹65,000 bracket',
        'Silent fan curve toggle for library / office meetings',
        'Dual SO-DIMM RAM and dual NVMe M.2 slots without warranty-void stickers',
      ],
      unmetNeeds: [
        'Entry gaming laptops that double as color-accurate creator machines',
        'Transparent sustained GPU TGP benchmarks published alongside peak wattage',
        'Lightweight GaN travel charging compatibility out of the box',
      ],
      existingLimitations: [
        'Shared CPU/GPU single-heatpipe coolers causing simultaneous thermal saturation',
        'Unlisted panel lottery between 62% sRGB and 100% sRGB variants under one SKU name',
      ],
      clusters: [
        DemandCluster(
          id: 'cluster_lap_01',
          clusterName: '100W USB-C PD Travel Charging Demand',
          explanation:
              '78% of student and hybrid-worker laptop reviews request standard 100W USB-C charging so they do not have to haul 700g power bricks.',
          sourceCount: 1620,
          exampleRequests: [
            'Why is there no USB-C charging when I only need office work on campus?',
            'Carrying a 180W brick everywhere ruins portability',
          ],
          category: 'Power & Portability',
        ),
        DemandCluster(
          id: 'cluster_lap_02',
          clusterName: 'Color-Accurate Display & Thermal Transparency',
          explanation:
              'Buyers feel misled by vague display claims and peak GPU wattages that throttle quickly in real gaming sessions.',
          sourceCount: 1340,
          exampleRequests: [
            'Washed-out 45% NTSC screen makes video editing impossible',
            'Show sustained GPU wattage after 30 minutes, not 1-minute peak numbers',
          ],
          category: 'Display & Thermals',
        ),
      ],
      opportunities: [
        DemandSignal(
          id: 'opp_lap_01',
          title: 'Sub-₹65,000 Creator-Ready Gaming Laptop (100% sRGB + 100W USB-C PD)',
          category: 'Computers & Hardware',
          problemDescription:
              'Budget gaming laptops cut corners on display color gamut (62% sRGB) and omit USB-C PD charging.',
          customerNeed:
              'One laptop capable of color-accurate design work, portable USB-C charging, and unthrottled 1080p gaming.',
          potentialSolution:
              'Standardize 99% sRGB 300-nit panels, dual-fan vapor cooling, and 100W Type-C PD input.',
          opportunityLevel: 'Critical',
          sourceCount: 1980,
          exampleQuotes: [
            '"Give me a real 100% sRGB screen and USB-C charging under ₹65k and I will buy immediately."',
          ],
        ),
      ],
    );
  }

  static DemandGhostAnalysis _smartwatchDemandDataset() {
    return const DemandGhostAnalysis(
      category: 'Wearable Tech & Smartwatches',
      recurringProblems: [
        'Misleading "Built-in GPS" marketing that actually requires carrying a smartphone',
        'Inaccurate optical heart rate and SpO2 spikes during high-intensity exercise',
        'Short 3-day real-world battery life when Always-On Display is switched on',
        'Frequent Bluetooth disconnects and missed notification sync on Android/iOS',
      ],
      requestedFeatures: [
        'True standalone multi-GNSS chip (GPS + GLONASS) under ₹3,000',
        'Direct Strava / GPX workout export without proprietary app lock-in',
        'Swim-proof 5ATM water rating instead of basic splash-only IP68',
        'Reliable 7-day battery with Always-On Display enabled',
      ],
      unmetNeeds: [
        'Honest fitness watches without inflated "medical-grade" sensor claims',
        'Phone-free outdoor running & cycling distance tracking on a budget',
      ],
      existingLimitations: [
        'Dozens of sub-₹2,500 brands rebadging identical RTOS boards without GNSS hardware',
        'Companion apps burdened with ads and unstable background services',
      ],
      clusters: [
        DemandCluster(
          id: 'cluster_sw_01',
          clusterName: 'Phone-Free Standalone GPS Demand',
          explanation:
              'Runners and cyclists repeatedly express frustration discovering "GPS" smartwatches only relay phone GPS.',
          sourceCount: 2140,
          exampleRequests: [
            'I bought this watch to run without my phone, but GPS refuses to start without Bluetooth',
            'Please label Connected-GPS honestly vs. real built-in GNSS',
          ],
          category: 'Location & Fitness Tracking',
        ),
        DemandCluster(
          id: 'cluster_sw_02',
          clusterName: 'Sensor Honesty & App Reliability',
          explanation:
              'Users report phantom heart rate readings and broken background sync across popular budget wearables.',
          sourceCount: 1580,
          exampleRequests: [
            'My watch recorded 78 BPM while sitting on my wooden desk',
            'Need clean Strava sync without bloated ad-filled companion apps',
          ],
          category: 'Biometric Integrity',
        ),
      ],
      opportunities: [
        DemandSignal(
          id: 'opp_sw_01',
          title: 'Verified Standalone GNSS Runner Watch Under ₹3,000',
          category: 'Wearable Tech',
          problemDescription:
              'Budget smartwatches lack real GNSS silicon and inflate biometric accuracy claims.',
          customerNeed:
              'Accurate phone-free run pacing, honest optical HR, and clean Strava export.',
          potentialSolution:
              'Pair a dedicated low-power GNSS chip with 5ATM sealing and zero-ad companion sync.',
          opportunityLevel: 'Critical',
          sourceCount: 2310,
          exampleQuotes: [
            '"Runners just want accurate standalone GPS and real heart-rate zones under ₹3k."',
          ],
        ),
      ],
    );
  }

  static DemandGhostAnalysis _speakerDemandDataset() {
    return const DemandGhostAnalysis(
      category: 'Personal Audio & Bluetooth Speakers',
      recurringProblems: [
        'Inflated "Peak Wattage" ratings hiding much lower continuous RMS output',
        'Heavy DSP bass compression above 75% volume outdoors',
        'No onboard hardware EQ profile memory (resets every power cycle)',
        'Proprietary barrel or micro-USB charging instead of fast USB-C PD',
      ],
      requestedFeatures: [
        'Honest continuous RMS wattage ratings alongside frequency response specs',
        'Onboard EQ presets stored directly in speaker flash memory',
        'IP67 dustproof + waterproof protection for beach/trail environments',
        'Low-latency AUX / USB-C wired audio fallback alongside Bluetooth 5.3',
      ],
      unmetNeeds: [
        'Portable speakers that retain bass punch outdoors without distortion',
        'Multi-unit party sync across standard firmware updates',
      ],
      existingLimitations: [
        'Peak burst wattage numbers misleading consumers comparing true loudness',
        'Smaller battery cells throttling playback to under 12 hours at outdoor volumes',
      ],
      clusters: [
        DemandCluster(
          id: 'cluster_spk_01',
          clusterName: 'RMS Output Honesty & Hardware EQ Memory',
          explanation:
              'Buyers complain that 30W "peak" speakers sound weaker than true 20W RMS units and forget EQ settings on reboot.',
          sourceCount: 1290,
          exampleRequests: [
            'Stop advertising peak watts — tell us actual continuous RMS power',
            'Save my custom bass/treble EQ inside the speaker so I do not need the app every time',
          ],
          category: 'Acoustic Output & DSP',
        ),
      ],
      opportunities: [
        DemandSignal(
          id: 'opp_spk_01',
          title: 'True 25W RMS IP67 Outdoor Speaker with Onboard EQ Flash',
          category: 'Personal Audio',
          problemDescription:
              'Budget speakers distort above 80% volume and lose app EQ settings after shutdown.',
          customerNeed:
              'Clean outdoor volume headroom, dustproof IP67 rating, and persistent custom EQ.',
          potentialSolution:
              'Use higher-headroom Class-D amplification, 5200mAh cells, and persistent DSP flash memory.',
          opportunityLevel: 'High',
          sourceCount: 1410,
          exampleQuotes: [
            '"True RMS rating and saved EQ profiles would immediately set a speaker apart."',
          ],
        ),
      ],
    );
  }

  static DemandGhostAnalysis _crossCategoryDemandDataset({String? customCategory}) {
    return DemandGhostAnalysis(
      category: customCategory ?? 'All Monitored Categories',
      recurringProblems: const [
        'Battery duration marketing tested at unrealistic minimum volume/brightness',
        'White-label hardware rebadging hiding identical flaws across multiple D2C brands',
        'Outdoor microphone wind distortion and thermal throttling under sustained load',
      ],
      requestedFeatures: const [
        '100W USB-C PD universal charging across laptops and portable audio',
        'Standalone GNSS GPS on budget fitness wearables',
        'True multipoint Bluetooth switching and physical tactile controls',
      ],
      unmetNeeds: const [
        'Transparent lab-verified performance metrics (RMS watts, sRGB %, ANC-on hours)',
        'Durable repairable/replaceable wear parts (foam tips, standard RAM/SSD slots)',
      ],
      existingLimitations: const [
        'Peak vs. sustained marketing claims creating high ClaimGap scores',
        'Limited independent testing metadata on marketplace product pages',
      ],
      clusters: const [
        DemandCluster(
          id: 'cluster_all_01',
          clusterName: 'Cross-Category Spec Inflation & Honesty Deficit',
          explanation:
              'Across audio, laptops, and wearables, customers consistently prioritize verified real-world endurance and accuracy over inflated peak numbers.',
          sourceCount: 3100,
          exampleRequests: [
            'Publish real ANC-on hours, RMS wattage, and sRGB coverage upfront',
            'Give us standalone GPS and USB-C PD charging instead of gimmicks',
          ],
          category: 'Cross-Category Trust Signal',
        ),
      ],
      opportunities: const [
        DemandSignal(
          id: 'opp_all_01',
          title: 'Verified Spec Integrity Hardware Tier',
          category: 'Cross-Category Opportunity',
          problemDescription:
              'Consumers distrust inflated peak marketing specs across consumer electronics.',
          customerNeed:
              'Independent, transparent performance specs matching daily usage conditions.',
          potentialSolution:
              'Lead with verified continuous metrics (RMS, sustained TGP, ANC-on battery, real GNSS).',
          opportunityLevel: 'High',
          sourceCount: 3100,
          exampleQuotes: [
            '"I just want specs that hold up in real daily use without fine print."',
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. RECOMMENDATION DATASETS (PRODUCT-AWARE)
  // ---------------------------------------------------------------------------
  static Recommendation getRecommendationForProduct(Product original) {
    switch (_resolveDomainKey(original)) {
      case 'smartphone':
        return _smartphoneRecommendation(original);
      case 'laptop':
        return _laptopRecommendation(original);
      case 'smartwatch':
        return _smartwatchRecommendation(original);
      case 'speaker':
        return _speakerRecommendation(original);
      case 'earbuds':
      default:
        return _earbudsRecommendation(original);
    }
  }

  static Recommendation _smartphoneRecommendation(Product original) {
    final isApple = original.name.toLowerCase().contains('iphone') || original.brand.toLowerCase().contains('apple');
    final altName = isApple ? 'Samsung Galaxy S24 5G 256GB' : 'iPhone 16 Pro 256GB';
    final altBrand = isApple ? 'Samsung' : 'Apple';
    final altPrice = isApple ? '₹74,999' : '₹1,19,900';

    final altProduct = Product(
      id: isApple ? 'prod_galaxy_s24' : 'prod_iphone_16_pro',
      name: altName,
      brand: altBrand,
      price: altPrice,
      category: 'Smartphones & Mobile Tech',
      imageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
      specs: const {
        'Display': '120Hz LTPO AMOLED',
        'Camera': '50MP Triple System',
        'Processor': 'Flagship 3nm/4nm Chipset',
      },
      rating: 4.6,
      reviewCount: 4210,
      shortDescription: 'Flagship smartphone offering top display quality and long-term OS software update support.',
      modelNumber: 'MX-SMART-2026',
    );

    return Recommendation(
      originalProduct: original,
      recommendedProduct: altProduct,
      selectionReason:
          '${altProduct.name} provides an audited flagship alternative to ${original.name}, featuring a 120Hz LTPO display, verified IP68 water sealing, and top customer feedback ratings.',
      keyAdvantages: const [
        'Verified Display Excellence: 120Hz LTPO panel with high outdoor peak luminance.',
        'Proven Ingress Protection: IP68 water submersion rating verified across laboratory logs.',
        'High Buyer Satisfaction: Rated 4.6/5 across 4,200+ verified customer reviews.',
      ],
      keyTradeOffs: const [
        'Retail Box Accessories: Power adapter brick is sold separately.',
      ],
      priceAdvantage: 'Competitive flagship pricing with long-term software update commitment',
      customerFeedbackDelta: '+28% higher customer satisfaction on display brightness and camera processing',
      specComparisons: const [
        SpecComparison(
          featureName: 'Display Panel & Refresh Rate',
          originalValue: '120Hz AMOLED / OLED',
          recommendedValue: '120Hz LTPO Dynamic OLED',
          winner: WinnerStatus.equal,
        ),
        SpecComparison(
          featureName: 'Water Submersion Protection',
          originalValue: 'IP68 Verified',
          recommendedValue: 'IP68 Verified',
          winner: WinnerStatus.equal,
        ),
        SpecComparison(
          featureName: 'Camera Video Recording',
          originalValue: '4K 60fps HDR',
          recommendedValue: '4K 60fps HDR Dolby Vision',
          winner: WinnerStatus.recommended,
        ),
      ],
    );
  }

  static Recommendation _earbudsRecommendation(Product original) {
    if (original.id == 'prod_earbuds_02') {
      final peer = MockProducts.sampleCatalog.firstWhere(
        (p) => p.id == 'prod_earbuds_01',
        orElse: () => MockProducts.sampleCatalog.first,
      );
      return Recommendation(
        originalProduct: original,
        recommendedProduct: original,
        selectionReason:
            '${original.name} is already the highest-integrity option in the sub-₹3,000 TWS category (Claim Gap Score 1.8 vs. 7.4 on ${peer.name}), delivering verified 32-hour battery life and IPX7 waterproofing.',
        keyAdvantages: const [
          'Lowest Claim Gap Score (1.8 / 10): Verified 30.8–32h battery matches marketing claims.',
          'IPX7 Submersible Waterproofing vs. IPX5 splash-only on budget peers.',
          'Dual MEMS beamforming microphones maintain clarity in outdoor wind.',
        ],
        keyTradeOffs: const [
          'Costs ₹300 more than budget alternatives like AcousticBeat AirPro TWS (₹2,799 vs. ₹2,499).',
          'Slightly thicker charging case (4mm taller) to house the 500mAh battery.',
        ],
        priceAdvantage: 'Already optimal price-to-truth ratio in its ₹2,500–₹3,000 bracket',
        customerFeedbackDelta: '+38% higher verified buyer satisfaction vs. category average',
        specComparisons: const [
          SpecComparison(
            featureName: 'Real-world Battery Duration',
            originalValue: '32 Hours Verified',
            recommendedValue: '32 Hours Verified (Best in Tier)',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Active Noise Cancellation',
            originalValue: '35dB Hybrid ANC',
            recommendedValue: '35dB Hybrid ANC',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Water Resistance Rating',
            originalValue: 'IPX7 Submersible',
            recommendedValue: 'IPX7 Submersible',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Category Claim Gap Score',
            originalValue: '1.8 / 10 (Low Gap)',
            recommendedValue: 'Category Leader',
            winner: WinnerStatus.recommended,
          ),
        ],
      );
    }

    final recommended = MockProducts.sampleCatalog.firstWhere(
      (p) => p.id == 'prod_earbuds_02',
      orElse: () => MockProducts.sampleCatalog[1],
    );

    return Recommendation(
      originalProduct: original,
      recommendedProduct: recommended,
      selectionReason:
          '${recommended.name} delivers verified 32-hour real-world battery life, superior 35dB Hybrid ANC isolation, and genuine IPX7 waterproofing within a similar budget bracket (${recommended.price}).',
      keyAdvantages: const [
        'Verified Battery Integrity: Real-world tests yield ~32 hours playtime (vs. ~18 hours measured on AcousticBeat AirPro).',
        'Superior Call Microphones: Uses dual MEMS beamforming mics with wind mesh isolation.',
        'True IPX7 Waterproofing: Submersible protection vs. basic IPX5 sweat splash rating.',
        'Lower Claim Gap Score: 1.8 vs. 7.4 on the searched product.',
      ],
      keyTradeOffs: const [
        'Price Difference: ₹300 higher purchase price (₹2,799 vs. ₹2,499).',
        'Charging Case Size: Case is 4mm thicker to house the 500mAh battery cell.',
      ],
      priceAdvantage: '₹300 difference (+12% cost for +78% higher verified battery duration & IPX7 rating)',
      customerFeedbackDelta: '+38% higher verified customer satisfaction on call clarity and battery life',
      specComparisons: const [
        SpecComparison(
          featureName: 'Real-world Battery Duration',
          originalValue: '18 Hours Verified (40h Claimed)',
          recommendedValue: '32 Hours Verified (35h Claimed)',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Active Noise Cancellation',
          originalValue: '28dB Standard ANC',
          recommendedValue: '35dB Hybrid ANC',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Water Resistance Rating',
          originalValue: 'IPX5 Splash Resistant',
          recommendedValue: 'IPX7 Submersible Waterproof',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Price Point',
          originalValue: '₹2,499',
          recommendedValue: '₹2,799',
          winner: WinnerStatus.original,
        ),
        SpecComparison(
          featureName: 'Bluetooth Codec Support',
          originalValue: 'AAC / SBC',
          recommendedValue: 'AAC / SBC / LDAC Ready',
          winner: WinnerStatus.recommended,
        ),
      ],
    );
  }

  static Recommendation _laptopRecommendation(Product original) {
    final recommended = MockProducts.sampleCatalog.firstWhere(
      (p) => p.id == 'prod_laptop_02',
      orElse: () => original,
    );

    if (original.id == recommended.id) {
      return Recommendation(
        originalProduct: original,
        recommendedProduct: recommended,
        selectionReason:
            '${original.name} leads the sub-₹65,000 gaming & creator tier with a verified 99% sRGB display, sustained 95W GPU delivery, and 100W USB-C Power Delivery.',
        keyAdvantages: const [
          'Verified 99% sRGB panel (no panel lottery across retail SKUs).',
          'Sustained 95W RTX 3050 TGP with dual independent vapor-assisted cooling.',
          '100W USB-C Power Delivery allows brick-free travel for office workloads.',
        ],
        keyTradeOffs: const [
          '2.25 kg chassis weight is heavier than non-gaming ultrabooks.',
          '₹3,500 premium over entry 62% sRGB competitors.',
        ],
        priceAdvantage: 'Best sustained thermal wattage & color accuracy per rupee under ₹65,000',
        customerFeedbackDelta: '+41% higher buyer satisfaction on display quality & thermal stability',
        specComparisons: const [
          SpecComparison(
            featureName: 'Display Color Gamut',
            originalValue: '99% sRGB Verified',
            recommendedValue: '99% sRGB Verified (Best in Tier)',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Sustained GPU Power',
            originalValue: '95W TGP Verified',
            recommendedValue: '95W TGP Verified',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'USB-C PD Charging',
            originalValue: '100W PD Supported',
            recommendedValue: '100W PD Supported',
            winner: WinnerStatus.equal,
          ),
        ],
      );
    }

    return Recommendation(
      originalProduct: original,
      recommendedProduct: recommended,
      selectionReason:
          '${recommended.name} resolves the display and thermal compromises of ${original.name}, delivering a verified 99% sRGB display (vs. 62% sRGB measured), sustained 95W RTX 3050 power, and 100W USB-C PD charging.',
      keyAdvantages: const [
        'True Color Accuracy: Verified 99% sRGB / 312-nit panel vs. 62.4% sRGB on Vortex G15.',
        'Unthrottled GPU Performance: Sustained 95W RTX 3050 TGP vs. 58W throttled sustained load.',
        'Portable Charging: Supports 100W USB-C Power Delivery in addition to its main adapter.',
        'Lower Claim Gap Score: 2.1 vs. 6.5 on Vortex G15.',
      ],
      keyTradeOffs: const [
        'Price Difference: ₹3,500 higher upfront cost (₹62,490 vs. ₹58,990).',
        'Slightly heavier 2.25 kg thermal chassis (+150g).',
      ],
      priceAdvantage: '+₹3,500 (+5.9% cost for +63% higher sustained GPU power & verified 99% sRGB panel)',
      customerFeedbackDelta: '+44% higher satisfaction among creators and competitive 1080p gamers',
      specComparisons: const [
        SpecComparison(
          featureName: 'Measured Display Gamut',
          originalValue: '62.4% sRGB (100% Claimed)',
          recommendedValue: '98.7% sRGB Verified',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Sustained GPU TGP',
          originalValue: '58W Sustained (75W Peak)',
          recommendedValue: '94–95W Sustained',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Travel USB-C PD Charging',
          originalValue: 'Not Supported (180W Barrel Only)',
          recommendedValue: '100W USB-C PD Supported',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Price Point',
          originalValue: '₹58,990',
          recommendedValue: '₹62,490',
          winner: WinnerStatus.original,
        ),
      ],
    );
  }

  static Recommendation _smartwatchRecommendation(Product original) {
    final recommended = MockProducts.sampleCatalog.firstWhere(
      (p) => p.id == 'prod_smartwatch_02',
      orElse: () => original,
    );

    if (original.id == recommended.id) {
      return Recommendation(
        originalProduct: original,
        recommendedProduct: recommended,
        selectionReason:
            '${original.name} is the highest-integrity fitness watch in its price tier, offering true standalone multi-GNSS tracking, 5ATM waterproofing, and accurate optical HR.',
        keyAdvantages: const [
          'True standalone multi-GNSS silicon (no smartphone required on runs).',
          'Heart rate within ±3 BPM of chest-strap reference.',
          'Verified 7-day endurance and 5ATM swim rating.',
        ],
        keyTradeOffs: const [
          '1.43" circular screen shows slightly less text per alert than 1.96" rectangular watches.',
        ],
        priceAdvantage: 'Best standalone GNSS accuracy under ₹3,000',
        customerFeedbackDelta: '+52% higher runner satisfaction vs. Connected-GPS watches',
        specComparisons: const [
          SpecComparison(
            featureName: 'GPS Architecture',
            originalValue: 'Standalone Multi-GNSS',
            recommendedValue: 'Standalone Multi-GNSS',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Water Resistance',
            originalValue: '5ATM Swim-Proof',
            recommendedValue: '5ATM Swim-Proof',
            winner: WinnerStatus.equal,
          ),
        ],
      );
    }

    return Recommendation(
      originalProduct: original,
      recommendedProduct: recommended,
      selectionReason:
          '${recommended.name} replaces misleading Connected-GPS and unverified sensor claims with a genuine standalone multi-GNSS chip, 5ATM swim-proof casing, and verified 7-day battery endurance for ₹2,699.',
      keyAdvantages: const [
        'True Standalone GPS: Built-in multi-GNSS tracks outdoor runs accurately without carrying a phone.',
        'Reliable Biometrics: 5-LED array stays within ±3 BPM of chest-strap benchmarks.',
        'True Swim Waterproofing: 5ATM rating vs. splash-only IP68 on PulseFit Ultra.',
        'Lower Claim Gap Score: 2.0 vs. 8.4 on PulseFit Ultra.',
      ],
      keyTradeOffs: const [
        'Price Difference: ₹700 higher price (₹2,699 vs. ₹1,999).',
        'Display Size: 1.43" circular AMOLED vs. 1.96" rectangular screen.',
      ],
      priceAdvantage: '+₹700 (+35% cost to gain genuine standalone GNSS & 5ATM waterproofing)',
      customerFeedbackDelta: '+52% higher verified buyer trust on GPS & fitness accuracy',
      specComparisons: const [
        SpecComparison(
          featureName: 'GPS Hardware',
          originalValue: 'Phone Relay Only (No GPS Chip)',
          recommendedValue: 'Standalone Multi-GNSS Chip',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Real-world Battery (AOD)',
          originalValue: '3.5 Days (10d Claimed)',
          recommendedValue: '7 Days Verified',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Water Rating',
          originalValue: 'IP68 Splash Only',
          recommendedValue: '5ATM Swim-Proof',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Price Point',
          originalValue: '₹1,999',
          recommendedValue: '₹2,699',
          winner: WinnerStatus.original,
        ),
      ],
    );
  }

  static Recommendation _speakerRecommendation(Product original) {
    final recommended = MockProducts.sampleCatalog.firstWhere(
      (p) => p.id == 'prod_speaker_02',
      orElse: () => original,
    );

    if (original.id == recommended.id) {
      return Recommendation(
        originalProduct: original,
        recommendedProduct: recommended,
        selectionReason:
            '${original.name} leads the portable speaker tier with verified 25W continuous RMS output, persistent hardware EQ memory, and full IP67 sealing.',
        keyAdvantages: const [
          'Honest 25W continuous RMS power without high-volume compression.',
          'Custom EQ profiles saved directly in onboard DSP flash.',
          'IP67 dustproof + waterproof enclosure.',
        ],
        keyTradeOffs: const [
          '680g weight is ~140g heavier due to larger 5200mAh dual-cell battery.',
        ],
        priceAdvantage: 'Highest verified RMS watts per rupee under ₹4,000',
        customerFeedbackDelta: '+34% higher outdoor audio clarity rating',
        specComparisons: const [
          SpecComparison(
            featureName: 'Continuous RMS Output',
            originalValue: '25W RMS Verified',
            recommendedValue: '25W RMS Verified',
            winner: WinnerStatus.equal,
          ),
          SpecComparison(
            featureName: 'Onboard EQ Memory',
            originalValue: 'Saved in DSP Flash',
            recommendedValue: 'Saved in DSP Flash',
            winner: WinnerStatus.equal,
          ),
        ],
      );
    }

    return Recommendation(
      originalProduct: original,
      recommendedProduct: recommended,
      selectionReason:
          '${recommended.name} delivers verified 25W continuous RMS power (76% higher real continuous output than ${original.name}\'s 14.2W RMS), persistent hardware EQ memory, and full IP67 dust/water protection.',
      keyAdvantages: const [
        'True Continuous Loudness: 25W verified RMS vs. 14.2W measured RMS (30W "Peak" claimed).',
        'Persistent Onboard EQ: Custom EQ profiles remain stored across power cycles.',
        'Full IP67 Dust + Water Protection: Adds dust sealing over IPX7.',
        'Lower Claim Gap Score: 1.9 vs. 4.5 on SoundWave Blast 30W.',
      ],
      keyTradeOffs: const [
        'Price Difference: ₹400 higher (₹3,699 vs. ₹3,299).',
        'Slightly heavier 680g weight for the 5200mAh battery.',
      ],
      priceAdvantage: '+₹400 (+12% cost for +76% higher verified continuous RMS output)',
      customerFeedbackDelta: '+34% higher buyer satisfaction at outdoor 75%+ listening volumes',
      specComparisons: const [
        SpecComparison(
          featureName: 'Continuous RMS Power',
          originalValue: '14.2W RMS (30W Peak Claimed)',
          recommendedValue: '24.8–25W RMS Verified',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Onboard EQ Memory',
          originalValue: 'Resets on Power Off',
          recommendedValue: 'Saved in DSP Flash',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Ingress Protection',
          originalValue: 'IPX7 Waterproof',
          recommendedValue: 'IP67 Dust & Waterproof',
          winner: WinnerStatus.recommended,
        ),
        SpecComparison(
          featureName: 'Price Point',
          originalValue: '₹3,299',
          recommendedValue: '₹3,699',
          winner: WinnerStatus.original,
        ),
      ],
    );
  }
}
