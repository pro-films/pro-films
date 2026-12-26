import '../core/models/models.dart';

/// Curated templates for:
/// 4. Couples & Portraits (2 templates, 7 shots)
/// 5. Car & Bike Rollers (2 templates, 7 shots)
/// 6. Events & Celebrations (2 templates, 7 shots)
const List<CinemaTemplate> kPortraitsMotorsEventsTemplates = <CinemaTemplate>[
  // ── 4A. Cinema Verité Dusk Walk ────────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_dusk_walk',
    title: 'Cinema Verité Dusk Walk',
    subtitle: 'Unforced laughter, soft blue-hour glow, and intimate 2.39:1 closeness.',
    coverAsset: 'assets/images/scenes/dusk_couples.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/939/939-720.mp4',
    occasion: OccasionCategory.couplesPortraits,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.anamorphic239,
    primaryMoodId: 'kodak_2383',
    signatureMovement: MovementType.handheldStaticBreath,
    editorialNote:
        'Shoot in the 25 minutes right after sunset when sky gradients stay silky cobalt and skin glows gently against warm practical storefront lamps.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'cvd_01',
        title: 'Linked Hands Track',
        logline: 'Low lateral tracking gliding alongside two figures moving shoulder-to-shoulder.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.lowAngleTracking,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Hip Level / Level 0°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Relaxed hip-level side cradle pacing 1.6m off-axis keeping wrists quiet.',
          startPosition:
              'Aligned perpendicular to the couple’s joined shoulders.',
          movementPath:
              'Walk smoothly side-by-side letting passing lamps streak lightly behind.',
          endFrame:
              'Joined fingers swaying smoothly in warm dusk light inside lower third.',
          quickChecklist: <String>[
            'Match their natural walking rhythm, not brisk speed',
            'Keep horizon locked dead flat at 0.0°',
            'Leave generous lead-room in direction of travel',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Natural unposed stroll—whisper one honest inside joke halfway across the block.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Walk casually shoulder-to-shoulder leaving small gap between arms.',
              hudBanner: 'CUE: BEGIN EASY WALK',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.9,
              action: 'Reach gently to interlock fingers without looking down.',
              hudBanner: 'CUE SUBJECT: INTERLOCK HANDS',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.6,
              action: 'Light playful shoulder bump right before shot ends.',
              hudBanner: 'CUE SUBJECT: PLAYFUL BUMP',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Walk slow and close, looking forward.',
            '2. At 2s, reach out and link hands softly.',
            '3. Give a gentle playful shoulder nudge.',
          ],
        ),
        proTip:
            'Give couples physical micro-tasks (linking hands, nudging shoulders) instead of saying “smile”—real chemistry shows instantly.',
      ),
      ShotSpec(
        id: 'cvd_02',
        title: 'Dusk Circle Orbit',
        logline: 'Warm rotating arc circling tight around unscripted laughter in twilight air.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.parallaxOrbit180,
        durationSeconds: 5.0,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Elbows anchored tight near ribs; keep center crosshair centered directly between their profiles.',
          startPosition:
              '2m away with twilight skyline behind both silhouettes.',
          movementPath:
              'Fluid half-circle stepping quietly around them in unbroken slow glide.',
          endFrame:
              'Faces catching final amber rim-light from opposite storefront.',
          quickChecklist: <String>[
            'Use Center Crosshair directly between faces',
            'Keep circle radius constant to preserve focus',
            'Stay silent once laughter begins',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Share one quiet moment completely ignoring the orbiting phone.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stand facing each other just 30cm apart, relaxed shoulders.',
              hudBanner: 'CUE: FACE EACH OTHER',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Foreheads lean softly together or share one quiet whispered line.',
              hudBanner: 'CUE SUBJECT: WHISPER CLOSE',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.1,
              action: 'Pull back just an inch laughing naturally into dusk air.',
              hudBanner: 'CUE SUBJECT: REAL LAUGH',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Face each other close, ignore camera.',
            '2. Whisper something funny at 2s.',
            '3. Hold the genuine laugh as we circle.',
          ],
        ),
        proTip:
            'Keep orbiting for one full second after they finish laughing—the softening exhale afterward is pure film gold.',
      ),
      ShotSpec(
        id: 'cvd_03',
        title: 'Silent Portrait Push',
        logline: 'Gentle push straight into soft eyes catching fading sky reflection.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.windowDiffused,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Two-handed telephoto hold; breathe out completely during the forward creep.',
          startPosition:
              '1.7m away framing tight head-and-shoulders with background melted softly.',
          movementPath:
              'Move forward just 40cm across 4.5s—imperceptible drift that draws viewers in.',
          endFrame:
              'Glowing catchlight across irises filling upper-middle third.',
          quickChecklist: <String>[
            'Switch to 2x Portrait for flattering compression',
            'Keep lens level straight across eye-line',
            'Focus-lock directly onto nearest eye',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Quiet warmth—no posing, just honest presence.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Rest chin comfortably toward partner’s shoulder.',
              hudBanner: 'CUE: REST ON SHOULDER',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.3,
              action: 'Shift eyes calmly upward straight into the lens.',
              hudBanner: 'CUE SUBJECT: EYES TO LENS',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.9,
              action: 'Soft natural breath; keep mouth relaxed.',
              hudBanner: 'CUE SUBJECT: SOFT BREATH',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Rest head gently on partner’s shoulder.',
            '2. At 2s, lift eyes calmly right to the lens.',
            '3. Stay soft and relaxed—no forced smile.',
          ],
        ),
        proTip:
            'Open sky acts like a giant overhead softbox; always face your subject toward the open western horizon at dusk.',
      ),
      ShotSpec(
        id: 'cvd_04',
        title: 'Verité Last Breath',
        logline: 'Anchored twilight tableau holding natural closeness as lights click on.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.handheldStaticBreath,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.ambientCandle,
        speed: MovementSpeed.staticBreath,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Feet planted shoulder-width, arms folded gently into chest cavity for organic warmth.',
          startPosition:
              '2.4m back letting streetlamps anchor left and right frame corners.',
          movementPath:
              'Hold steady letting tiny breath drift keep the frame alive.',
          endFrame:
              'Timeless final still holding both silhouettes cleanly under glowing bulbs.',
          quickChecklist: <String>[
            'Confirm zero distracting pedestrians entering edge',
            'Let ambient city dusk murmur fill the track',
            'Hold 1 full second past action before cutting',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Unhurried pause at the end of a long evening walk.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stand side-by-side resting close under evening glow.',
              hudBanner: 'CUE: HOLD CLOSE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.0,
              action: 'One partner softly brushes coat collar or tucks loose hair.',
              hudBanner: 'CUE SUBJECT: TUCK HAIR/COLLAR',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.7,
              action: 'Both turn softly down the illuminated sidewalk.',
              hudBanner: 'CUE SUBJECT: LOOK DOWN STREET',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Stand warmly close under the streetlamps.',
            '2. Brush hair back or fix partner’s collar.',
            '3. Turn together toward the glowing street.',
          ],
        ),
        proTip:
            'Ending a sequence on a still breath shot lets viewers absorb emotion instead of rushing off the cut.',
      ),
    ],
  ),

  // ── 4B. Editorial Monochrome Portrait ──────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_noir_portrait',
    title: 'Editorial Monochrome Portrait',
    subtitle: 'Silver-halide contrast, hard side light, and sculpted studio shadow.',
    coverAsset: 'assets/images/scenes/noir_portrait.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/4815/4815-720.mp4',
    occasion: OccasionCategory.couplesPortraits,
    difficulty: ShotDifficulty.intermediate,
    aspectRatio: CinemaAspectRatio.vertical9x16,
    primaryMoodId: 'noir_contrast',
    signatureMovement: MovementType.dollyPushIn,
    editorialNote:
        'Shoot in real Noir Contrast live preview so you see light-to-shadow geometry immediately instead of guessing how color will convert later.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'emp_01',
        title: 'Chiaroscuro Push-In',
        logline: 'Crisp slow approach carving cheekbone highlight directly out of black shadow.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.hardBacklight,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'noir_contrast',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Steady two-hand hold braced close to sternum, gliding straight on flat floor.',
          startPosition:
              '1.8m away shooting from the shadow side of the subject’s face.',
          movementPath:
              'Close 40cm evenly across 4.5s preserving razor-sharp eye contrast.',
          endFrame:
              'Classic Rembrandt light triangle illuminating far cheek inside deep velvet black.',
          quickChecklist: <String>[
            'Switch live LUT dial to NOIR for contrast check',
            'Drop exposure -0.7 EV so shadows fall pure black',
            'Aim phone straight along eye-line height',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Minimal stillness—magazine cover intensity with quiet strength.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Face fully sideways toward the hard window beam.',
              hudBanner: 'CUE: HOLD SIDE PROFILE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Rotate chin only 30° toward lens until far eye catches light.',
              hudBanner: 'CUE SUBJECT: TURN CHIN 30°',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.9,
              action: 'Hold intense unblinking gaze straight into camera.',
              hudBanner: 'CUE SUBJECT: LOCK GAZE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Start looking sideways into the bright light.',
            '2. Slowly rotate chin 30° toward camera.',
            '3. Hold calm eyes straight into the lens.',
          ],
        ),
        proTip:
            'Always position yourself on the shadow side of the subject—short lighting instantly sculpts depth on every face.',
      ),
      ShotSpec(
        id: 'emp_02',
        title: 'Diagonal Shadow Dutch',
        logline: 'Canted geometric frame slicing Venetian blind or doorway light across jaw.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.dutchTiltLock,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Low Eye / Dutch -12°',
        angleCategory: AngleCategory.dutchRoll,
        lightingCondition: LightingCondition.hardBacklight,
        targetRollDegrees: -12.0,
        speed: MovementSpeed.staticBreath,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'noir_contrast',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Roll phone counter-clockwise until amber horizon locks onto -12°.',
          startPosition:
              '1.4m low angle catching clean doorway shadow stripe.',
          movementPath:
              'Controlled zero-translation hold letting shadow stripe cut cleanly.',
          endFrame:
              'Architectural monochrome poster frame echoing classic 1960s cinema.',
          quickChecklist: <String>[
            'Hold roll steady at -12° using gyro lock',
            'Keep shadows pure without lifted milky haze',
            'Verify highlight beam stays cleanly off lens flare',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Architectural pose using jaw and collar lines boldly against diagonal light.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Lean calmly against dark doorway frame.',
              hudBanner: 'CUE: LEAN IN DOORWAY',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Tilt head gently into the bright light beam.',
              hudBanner: 'CUE SUBJECT: CATCH BEAM',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Sweep hand slowly across lapel or necklace.',
              hudBanner: 'CUE SUBJECT: BRUSH LAPEL',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Rest lightly against the doorway edge.',
            '2. Lean head quietly into the light stripe.',
            '3. Slowly adjust jacket lapel or collar.',
          ],
        ),
        proTip:
            'In black-and-white, texture is color: wool coats, silk sheen, and brick grain carry twice the visual richness.',
      ),
      ShotSpec(
        id: 'emp_03',
        title: 'Dark Retreat Fade',
        logline: 'Measured backward glide leaving subject carved solo inside empty negative space.',
        occasion: OccasionCategory.couplesPortraits,
        movementType: MovementType.slowPullBackReveal,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.windowDiffused,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'noir_contrast',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Balanced rear step with phone glued near sternum line.',
          startPosition:
              '1.1m tight portrait centered on lit iris.',
          movementPath:
              'Back smoothly 4 quiet paces opening vast dark room wall.',
          endFrame:
              'Solitary dramatic sculpture inside 75% negative matte shadow.',
          quickChecklist: <String>[
            'Keep floor behind completely clear',
            'Keep vertical frame plumb—zero wobble',
            'Fade finish on composed still posture',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Calm disappearing look back toward off-camera window.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold crisp gaze straight through the lens.',
              hudBanner: 'CUE: HOLD LENS GAZE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.1,
              action: 'Drop gaze quietly toward floor and turn shoulder 45°.',
              hudBanner: 'CUE SUBJECT: DROP GAZE & TURN',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.8,
              action: 'Exhale and freeze inside shadow plane.',
              hudBanner: 'CUE SUBJECT: FREEZE IN SHADOW',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Meet the camera calmly at start.',
            '2. At 2s, drop eyes softly and turn shoulder.',
            '3. Stay frozen as shadows swallow frame.',
          ],
        ),
        proTip:
            'Negative space sells prestige fashion reels—never zoom in to fill edges when an open wall tells the story better.',
      ),
    ],
  ),

  // ── 5A. Low-Angle Car Reveal ───────────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_car_reveal',
    title: 'Low-Angle Car Reveal',
    subtitle: 'Aggressive asphalt stance, clean bodywork reflections, and precision whip hits.',
    coverAsset: 'assets/images/scenes/car_reveal.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/35540/35540-720.mp4',
    occasion: OccasionCategory.carBikeRollers,
    difficulty: ShotDifficulty.advanced,
    aspectRatio: CinemaAspectRatio.anamorphic239,
    primaryMoodId: 'moody_emerald',
    signatureMovement: MovementType.foregroundWipeReveal,
    editorialNote:
        'Shoot blue-hour or overcast—midday sun creates harsh glare hot spots across hoods. Wipe reflections stay liquid at low inverted camera angles.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'lac_01',
        title: 'Fender Reflection Wipe',
        logline: 'Low lateral wipe emerging behind tire arch unveiling menacing DRL signature.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.foregroundWipeReveal,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Axle Height / Tilt Up 8°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.overcastSoft,
        targetPitchDegrees: 8.0,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Invert rig tightly just 18cm off asphalt; brace elbow firmly over bent front knee.',
          startPosition:
              'Right behind dark front quarter wall/pillar occluding headlight cluster.',
          movementPath:
              'Slide laterally rightward 70cm until glowing headlamp slices crisply across screen.',
          endFrame:
              'Three-quarter aggressive stance framed razor low with wide horizon line.',
          quickChecklist: <String>[
            'Clean smudges off glossy headlight plastic',
            'Drop exposure -0.7 EV so DRL LEDs stay crisp',
            'Switch phone upside-down for true axle height',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Driver triggers unlock pulse right as headlight clears the foreground edge.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Wait off-camera with key fob ready and lights off.',
              hudBanner: 'CUE: LIGHTS OFF STANDBY',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.6,
              action: 'Press unlock button so DRLs flash awake sharply.',
              hudBanner: 'CUE SUBJECT: TRIGGER DRL FLASH',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.1,
              action: 'Keep wheels turned slightly toward camera showing alloy face.',
              hudBanner: 'CUE SUBJECT: HOLD WHEEL ANGLE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Stand off-frame with headlights off.',
            '2. At 1.6s, tap unlock to wake the lights.',
            '3. Stay hidden while camera finishes reveal.',
          ],
        ),
        proTip:
            'Always turn front steering slightly toward the camera so the viewer sees sculpted wheel spokes rather than black rubber.',
      ),
      ShotSpec(
        id: 'lac_02',
        title: 'Splitter Asphalt Track',
        logline: 'Razor-low tracking run gliding along side skirt reflections and rolling wheel.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.lowAngleTracking,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Ground Skim / +5°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.goldenHour,
        targetPitchDegrees: 5.0,
        speed: MovementSpeed.dynamicMove,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Inverted two-hand low carry, knees deeply bent moving smoothly parallel to rocker panel.',
          startPosition:
              'Safe 1.8m lateral clearance beside rear quarter panel.',
          movementPath:
              'Track forward past door seam directly toward front caliper.',
          endFrame:
              'Sky reflection tearing diagonally across brushed metallic door crease.',
          quickChecklist: <String>[
            'Use closed safe lot—never track live traffic lanes',
            'Use 0.5x Ultra Wide to exaggerate bodywork length',
            'Check horizon stays glued near 0.0° amber',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Creep smoothly forward at constant 3 mph idle speed inside marked lane.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold brake cleanly waiting on camera mark.',
              hudBanner: 'CUE: HOLD BRAKE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.0,
              action: 'Release brake smoothly into steady rolling idle.',
              hudBanner: 'CUE SUBJECT: ROLL SLOW & STEADY',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.8,
              action: 'Feather brake smoothly to clean halt on mark.',
              hudBanner: 'CUE SUBJECT: CLEAN STOP',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold brake still until cue flashes.',
            '2. Creep forward at ultra-smooth walking pace.',
            '3. Brake gently—no nose-dive stop.',
          ],
        ),
        proTip:
            'Shooting a car at walking speed in 60fps then slowing to 24fps creates buttery \$50k commercial tracking with zero risk.',
      ),
      ShotSpec(
        id: 'lac_03',
        title: '180° Aero Orbit',
        logline: 'Sweeping half-orbit pivoting off front fender revealing dramatic cockpit profile.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.parallaxOrbit180,
        durationSeconds: 5.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Headlight Level / 0°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Keep Center Crosshair pinned squarely on side mirror or door badge.',
          startPosition:
              'Dead-on front bumper line 2.6m out.',
          movementPath:
              'Arc evenly around front corner ending parallel beside rear wing.',
          endFrame:
              'Sculpted sunset haunches glowing across sweeping coupe roofline.',
          quickChecklist: <String>[
            'Trace an even chalk/visual arc at fixed radius',
            'Keep vertical pitch frozen through orbit',
            'Wipe camera lens for crisp flare control',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Driver stepping cleanly out of door or resting forearm on sill.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Sit inside gripping wheel quietly in silhouette.',
              hudBanner: 'CUE: HOLD INSIDE COCKPIT',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.5,
              action: 'Crack driver door slightly and step out smoothly.',
              hudBanner: 'CUE SUBJECT: EXIT COCKPIT',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.5,
              action: 'Push door quietly shut without slamming.',
              hudBanner: 'CUE SUBJECT: SHUT DOOR CALMLY',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Sit calmly behind wheel as camera starts.',
            '2. Mid-orbit, smoothly open door and step out.',
            '3. Close door softly without looking at lens.',
          ],
        ),
        proTip:
            'Remove parking lot poles from background reflections by circling slightly closer during peak dusk sky glow.',
      ),
      ShotSpec(
        id: 'lac_04',
        title: 'Taillight Departure Whip',
        logline: 'Crisp low tail hold punctuated by a whip pan matching exhaust bark.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.whipPanTransition,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Diffuser Height / +4°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.neonNight,
        targetPitchDegrees: 4.0,
        speed: MovementSpeed.whipFast,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Strong athletic crouch behind diffuser edge keeping phone firmly locked flat.',
          startPosition:
              'Centered directly on dual exhaust tips 1.8m rear-offset.',
          movementPath:
              'Hold steady 2.2s as brake lights brighten, then whip crisply rightward matching exit.',
          endFrame:
              'Glowing ruby taillight streak tearing horizontally across frame.',
          quickChecklist: <String>[
            'Stay well off direct exhaust centerline heat',
            'Drop exposure -1.0 EV so LED tailbar stays rich red',
            'Snap whip straight from hips—zero tilt drift',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Driver taps brake lightly, then holds clean controlled pull-away.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Idle steadily holding neutral brake reflection.',
              hudBanner: 'CUE: IDLE & HOLD',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.4,
              action: 'Tap brake/throttle gently for crisp light flare.',
              hudBanner: 'CUE SUBJECT: BRAKE PULSE',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.4,
              action: 'Roll cleanly off the line toward lane right.',
              hudBanner: 'CUE SUBJECT: SMOOTH DEPART',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold steady idle at start.',
            '2. Give one crisp brake light tap at 1.4s.',
            '3. Pull away smoothly straight down lane.',
          ],
        ),
        proTip:
            'Overcast dusk turns brake LEDs into glowing ruby bars without blowing out license plates or paint.',
      ),
    ],
  ),

  // ── 5B. Canyon Apex Moto Sequence ──────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_canyon_moto',
    title: 'Canyon Apex Moto Sequence',
    subtitle: 'Helmet visor reflections, canted lean energy, and golden ridge dust.',
    coverAsset: 'assets/images/scenes/canyon_moto.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/31974/31974-720.mp4',
    occasion: OccasionCategory.carBikeRollers,
    difficulty: ShotDifficulty.advanced,
    aspectRatio: CinemaAspectRatio.widescreen16x9,
    primaryMoodId: 'kodak_2383',
    signatureMovement: MovementType.dutchTiltLock,
    editorialNote:
        'Keep every static camera setup firmly planted on safe gravel pull-outs outside the riding line.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'cam_01',
        title: 'Visor Dutch Lock',
        logline: 'Aggressive canted portrait reflecting mountain sunset right across helmet visor.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.dutchTiltLock,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Tank Height / Dutch +15°',
        angleCategory: AngleCategory.dutchRoll,
        lightingCondition: LightingCondition.goldenHour,
        targetRollDegrees: 15.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Steady two-hand lock pitched +15° clockwise to align tank stripe diagonally.',
          startPosition:
              'Standing angled off front brake lever at 1.4m distance.',
          movementPath:
              'Minimal subtle lean-in keeping horizon lock blazing amber at +15°.',
          endFrame:
              'Tinted visor filled edge-to-edge with warm canyon ridgeline.',
          quickChecklist: <String>[
            'Verify gyro leveler locks at +15°',
            'Watch your own reflection inside tinted shield',
            'Lock focus precisely on visor chin vent',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Focused pre-ride ritual locking visor down cleanly before roll-out.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Rest both gloved hands lightly on handlebar grips, visor raised.',
              hudBanner: 'CUE: VISOR UP ON BARS',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Snap visor cleanly shut with crisp left-hand click.',
              hudBanner: 'CUE SUBJECT: SNAP VISOR SHUT',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Dip chin toward tank reading canyon straight ahead.',
              hudBanner: 'CUE SUBJECT: TUCK CHIN',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hands on bars with visor open.',
            '2. At 1.5s, snap visor shut crisply.',
            '3. Dip head down focused on the road.',
          ],
        ),
        proTip:
            'The crisp mechanical click of a helmet visor makes a killer audio match-cut straight into the engine start.',
      ),
      ShotSpec(
        id: 'cam_02',
        title: 'Apex Whip Follow',
        logline: 'Stationary pull-out fluid whip tracing rider slicing cleanly through golden bend.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.whipPanTransition,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Knee Height / Level 0°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.whipFast,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Feet firmly planted perpendicular to turnout gravel, elbows jammed tight into ribs.',
          startPosition:
              'Wide turnout 4m safe outside corner apex facing incoming straight.',
          movementPath:
              'Track rider entering left, accelerate hip twist smoothly matching peak speed exiting right.',
          endFrame:
              'Golden dust streak and tail light melting rightward across frame.',
          quickChecklist: <String>[
            'Never stand on the outside runoff patch of a live bend',
            'Twist strictly from hips keeping vertical pitch flat',
            'Track the rider’s headlight inside center third',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Smooth relaxed canyon lean right down the predictable marked lane line.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Roll steadily toward corner entry keeping constant speed.',
              hudBanner: 'CUE: ENTER APPROACH',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Commit smoothly through apex maintaining relaxed elbows.',
              hudBanner: 'CUE SUBJECT: HOLD CLEAN LEAN',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.7,
              action: 'Stand bike upright accelerating smoothly out right.',
              hudBanner: 'CUE SUBJECT: EXIT STRAIGHT',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Approach smoothly—no dramatic speed needed.',
            '2. Hold clean predictable line past turnout.',
            '3. Power softly upright out of the bend.',
          ],
        ),
        proTip:
            'Even a moderate legal pace feels ferocious when captured low at knee height with a panning hip whip.',
      ),
      ShotSpec(
        id: 'cam_03',
        title: 'Overlook Jib Reveal',
        logline: 'Rising boom past tank and leather jacket revealing winding canyon ribbon.',
        occasion: OccasionCategory.carBikeRollers,
        movementType: MovementType.craneJibTiltUp,
        durationSeconds: 5.0,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Seat -> Overhead / +14°',
        angleCategory: AngleCategory.craneVertical,
        lightingCondition: LightingCondition.goldenHour,
        targetPitchDegrees: 14.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Deep crouch behind parked rear tire, rising cleanly to full arm extension.',
          startPosition:
              'Close beside rear swingarm occluding valley drop.',
          movementPath:
              'Lift steadily vertically pitching up past rider helmet into sweeping canyon curves.',
          endFrame:
              'Epic final hero shot crowning parked bike against warm sunset switchbacks.',
          quickChecklist: <String>[
            'Keep kickstand rock solid on level asphalt',
            'Smooth legs lift—no jerky shoulder bounce',
            'Expose -0.5 EV to preserve amber sky gradient',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Victory pause taking off gloves to look out over the climb.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Sit perched loosely on parked bike facing ridge.',
              hudBanner: 'CUE: REST ON BIKE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.3,
              action: 'Remove helmet softly or tuck gloves cleanly onto tank.',
              hudBanner: 'CUE SUBJECT: SET GLOVES/HELMET',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.1,
              action: 'Exhale looking far down the twisting pass.',
              hudBanner: 'CUE SUBJECT: SURVEY PASS',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Sit relaxed on the parked bike.',
            '2. Smoothly lift helmet or rest gloves on tank.',
            '3. Hold calm gaze across the valley below.',
          ],
        ),
        proTip:
            'Always frame the winding road leading away into the background so the viewer instantly feels the journey covered.',
      ),
    ],
  ),

  // ── 6A. Candlelight Toast Sequence ─────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_candle_toast',
    title: 'Candlelight Toast Sequence',
    subtitle: 'Glowing glassware, intimate dinner laughs, and warm celebration film grain.',
    coverAsset: 'assets/images/scenes/candle_toast.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/40524/40524-720.mp4',
    occasion: OccasionCategory.eventsCelebrations,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.vertical9x16,
    primaryMoodId: 'vintage_16mm',
    signatureMovement: MovementType.foregroundWipeReveal,
    editorialNote:
        'Turn off overhead fluorescent fixtures whenever possible—tiny tea candles and table lamps instantly transform ordinary dinners into A24-level warmth.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'cts_01',
        title: 'Glassware Candle Wipe',
        logline: 'Drifting past blurred wine stems to unveil friends leaning in with laughter.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.foregroundWipeReveal,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Table Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.ambientCandle,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Seated smoothly across table corner, sliding forearms quietly on flat surface.',
          startPosition:
              'Behind foreground candle glass creating glowing amber bokeh edge.',
          movementPath:
              'Slide right 35cm until laughing guest clears glass rim cleanly.',
          endFrame:
              'Rich golden highlights framing smiling profiles around table.',
          quickChecklist: <String>[
            'Never sweep lens straight across open candle flame',
            'Keep vertical tilt flat at 0.0°',
            'Drop exposure -0.5 EV for glowing candle skin',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Warm table chemistry—react to the story, never glance directly down the lens.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Lean softly inward toward middle of table listening.',
              hudBanner: 'CUE: LEAN IN LISTENING',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.7,
              action: 'Break into warm head-tilt laugh catching candlelight.',
              hudBanner: 'CUE SUBJECT: WARM LAUGH',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.1,
              action: 'Reach gently toward wine stem in anticipation.',
              hudBanner: 'CUE SUBJECT: TOUCH GLASS STEM',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Lean casually inward chatting warmly.',
            '2. Let out a natural laugh around 1.7s.',
            '3. Reach softly toward your glass stem.',
          ],
        ),
        proTip:
            'Shooting through the curved rim of a crystal glass bends candlelight into effortless anamorphic-like bokeh streaks.',
      ),
      ShotSpec(
        id: 'cts_02',
        title: 'Overhead Clink Flat-Lay',
        logline: 'Crisp top-down glide over plates and candles meeting dead-center in a toast.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.overheadFlatLayGlide,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Nadir 90° Overhead',
        angleCategory: AngleCategory.overheadNadir,
        lightingCondition: LightingCondition.ambientCandle,
        targetPitchDegrees: -90.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Stand tall safely beside table, phone rigidly flat overhead angled dead downward.',
          startPosition:
              'Centered directly over main table centerpiece candles.',
          movementPath:
              'Smooth short glide forward 25cm syncing right with incoming glasses.',
          endFrame:
              'Radiating symmetry of arms, glassware, and glowing flicker.',
          quickChecklist: <String>[
            'Confirm zero overhead fixture shadow crosses hands',
            'Keep wrists strictly parallel to tablecloth',
            'Wait cleanly 0.5s after clink finishes',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Choreographed slow-motion toast meeting cleanly over table center.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Keep all glasses resting at outer table ring.',
              hudBanner: 'CUE: GLASSES AT EDGE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Bring all rims inward together slowly for gentle clink.',
              hudBanner: 'CUE SUBJECT: CLINK CENTER',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Hold toast half-second before pulling back softly.',
              hudBanner: 'CUE SUBJECT: HOLD & PULL BACK',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold glasses down at the outer edge.',
            '2. Smoothly lift and clink gently at center.',
            '3. Pause one beat, then pull softly back.',
          ],
        ),
        proTip:
            'Ask everyone to toast at half speed—rushed real-life clinks vanish in 4 frames on a 24fps timeline.',
      ),
      ShotSpec(
        id: 'cts_03',
        title: 'Push to Toast Speaker',
        logline: 'Emotional close-in tracking raising glass as room erupts warmly.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.ambientCandle,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Two-hand tight grip gliding quietly across table gap.',
          startPosition:
              '1.5m across focusing on warm backlit eyes of host.',
          movementPath:
              'Steady calm 30cm push inward while glass rises softly into lower frame.',
          endFrame:
              'Glowing eyes brimming with genuine warmth over raised rim.',
          quickChecklist: <String>[
            'Use 2x Portrait so candlelight melts into circles',
            'Lock focus on speaker’s near eye',
            'Hold breath cleanly as glass lifts',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Heartfelt toast beat leading directly into warm sip.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold glass near collarbone scanning friends warmly.',
              hudBanner: 'CUE: SCAN TABLE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.0,
              action: 'Raise glass slightly upward saying one short sincere line.',
              hudBanner: 'CUE SUBJECT: RAISE GLASS',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.7,
              action: 'Soft genuine smile melting into brief nod.',
              hudBanner: 'CUE SUBJECT: WARM NOD',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Look warmly across your friends.',
            '2. Raise your glass clearly around 2s.',
            '3. Hold a relaxed, sincere smile.',
          ],
        ),
        proTip:
            'Keep table mic unobstructed—real laughter and glass chime underneath music immediately elevates celebration edits.',
      ),
      ShotSpec(
        id: 'cts_04',
        title: 'Table Glow Retreat',
        logline: 'Lingering reverse pullback expanding intimate toast into full glowing room.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.slowPullBackReveal,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Standing Chest / -6°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.ambientCandle,
        targetPitchDegrees: -6.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Clear chair path behind you first; glide straight backward smoothly at chest height.',
          startPosition:
              'Tight over laughing shoulders beside candle bouquet.',
          movementPath:
              'Steady 4-step retreat capturing full long dinner table ambiance.',
          endFrame:
              'Golden oasis of friends glowing warm inside soft dark dining room.',
          quickChecklist: <String>[
            'Confirm clear floor behind chairs before rolling',
            'Keep candle table centered dead vertically',
            'Let room noise fade calmly across final second',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Joyful natural conversation carrying on effortlessly without stopping for camera.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Lower glasses happily after toast.',
              hudBanner: 'CUE: LOWER GLASSES',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.9,
              action: 'Turn warmly to neighbor exchanging smiles.',
              hudBanner: 'CUE SUBJECT: TURN TO NEIGHBOR',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.6,
              action: 'Keep natural dinner energy alive through cut.',
              hudBanner: 'CUE SUBJECT: STAY IN MOMENT',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Set glasses warmly back onto table.',
            '2. Chat naturally with the person beside you.',
            '3. Stay in the moment—ignore camera moving back.',
          ],
        ),
        proTip:
            'Ending a party video by pulling back into negative room darkness creates an unforgettable nostalgic movie fade.',
      ),
    ],
  ),

  // ── 6B. Afterparty Flash & Motion ──────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_afterparty_motion',
    title: 'Afterparty Flash & Motion',
    subtitle: 'High-energy kinetic whips, canted disco beats, and raw nightlife pulse.',
    coverAsset: 'assets/images/scenes/afterparty_motion.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/14116/14116-720.mp4',
    occasion: OccasionCategory.eventsCelebrations,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.vertical9x16,
    primaryMoodId: 'tokyo_cyber',
    signatureMovement: MovementType.whipPanTransition,
    editorialNote:
        'Cut every shot tightly on snare hits (0.8s–1.8s usable slices). Let neon practicals and motion streaks embrace joyful imperfection.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'afm_01',
        title: 'Disco Whip Bridge',
        logline: 'Electric fast snap sweeping across dancers straight into next beat drop.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.whipPanTransition,
        durationSeconds: 3.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Chest Level / Level 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.neonNight,
        speed: MovementSpeed.whipFast,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Compact chest hold; pivot decisively from hips on exact downbeat.',
          startPosition:
              'Edge of dancefloor framed brightly by magenta/amber wash.',
          movementPath:
              'Ride rhythm cleanly 1.7s, then whip hard 100° right on snare hit.',
          endFrame:
              'Smearing club lasers painting crisp transition canvas.',
          quickChecklist: <String>[
            'Use 0.5x lens to capture full crowd energy',
            'Twist from hips, not weak wrist flicks',
            'Ride 1/30s–1/50s feel for juicy streak blur',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Uninhibited celebration moment—look past phone into crowd glow.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Bounce naturally with beat facing dancefloor lights.',
              hudBanner: 'CUE: RIDE THE BEAT',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.3,
              action: 'Throw one hand lightly toward overhead strobes.',
              hudBanner: 'CUE SUBJECT: HAND TO LIGHTS',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Spin head laughing straight into camera whip.',
              hudBanner: 'CUE SUBJECT: SPIN & LAUGH',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Move cleanly with the music.',
            '2. Raise a hand into the neon glow mid-shot.',
            '3. Laugh wide as the camera whips away.',
          ],
        ),
        proTip:
            'Always shoot whip transitions in pairs (exit right -> enter left) for seamless beat-synced club edits.',
      ),
      ShotSpec(
        id: 'afm_02',
        title: 'Strobe Dutch Lock',
        logline: 'Tilted wide frame amplifying raw underground energy and overhead beam geometry.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.dutchTiltLock,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Low Chest / Dutch -16°',
        angleCategory: AngleCategory.dutchRoll,
        lightingCondition: LightingCondition.neonNight,
        targetRollDegrees: -16.0,
        speed: MovementSpeed.dynamicMove,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Lock phone counter-clockwise onto -16° amber tick before pressing Record.',
          startPosition:
              'Low hip position pointing upward toward colorful rigging beams.',
          movementPath:
              'Slight rhythmic push-pull breathing straight on beat.',
          endFrame:
              'Bold diagonal laser geometry slicing cleanly across frame.',
          quickChecklist: <String>[
            'Avoid direct high-power laser beams hitting sensor',
            'Drop exposure -0.7 EV for saturated neon glow',
            'Lock Dutch angle confidently—own the tilt',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Main-character crowd stance standing tall in front of backlighting.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold shoulders broad leaning playfully back into lights.',
              hudBanner: 'CUE: OWN THE STANCE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Adjust sunglasses or nod calmly twice on bass hit.',
              hudBanner: 'CUE SUBJECT: NOD ON BASS',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Step right toward glowing crowd silhouette.',
              hudBanner: 'CUE SUBJECT: STEP INTO CROWD',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Stand bold with lights behind you.',
            '2. Drop two cool nods right on the beat.',
            '3. Step smoothly back into the music.',
          ],
        ),
        proTip:
            'Be careful around club lasers—keep your lens shielded from direct beams to protect phone camera sensors.',
      ),
      ShotSpec(
        id: 'afm_03',
        title: 'Overhead Dance Orbit',
        logline: 'Spinning elevated arc turning glowing hands and confetti into hypnotic vortex.',
        occasion: OccasionCategory.eventsCelebrations,
        movementType: MovementType.parallaxOrbit180,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'High Eye / Tilt Down 10°',
        angleCategory: AngleCategory.craneVertical,
        lightingCondition: LightingCondition.neonNight,
        targetPitchDegrees: -10.0,
        speed: MovementSpeed.dynamicMove,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Raise phone just above head height tilting down 10° with elbows steady.',
          startPosition:
              'Close perimeter framing friend group centered inside neon pool.',
          movementPath:
              'Smooth energetic half-orbit sliding around circle of shoulders.',
          endFrame:
              'Radiant burst of color trails and candid celebration joy.',
          quickChecklist: <String>[
            'Hold camera tightly with both hands in crowds',
            'Keep subject center-locked using crosshair',
            'Catch backlight flare softly off side edges',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Authentic group celebration energy—arms raised toward center beat.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Gather tight shoulder-to-shoulder smiling around center.',
              hudBanner: 'CUE: HUDDLE CLOSE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.8,
              action: 'Throw hands upward cheering softly together.',
              hudBanner: 'CUE SUBJECT: HANDS UP',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.3,
              action: 'Look across at friends bursting into real laugh.',
              hudBanner: 'CUE SUBJECT: LAUGH TOGETHER',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Huddle tight with friends around center.',
            '2. At 1.8s, throw hands up together.',
            '3. Look at each other and enjoy the rush.',
          ],
        ),
        proTip:
            'Slightly high framing (-10° tilt down) flatters packed party groups and stops foreground backs from blocking key faces.',
      ),
    ],
  ),
];
