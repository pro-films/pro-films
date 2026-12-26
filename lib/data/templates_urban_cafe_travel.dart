import '../core/models/models.dart';

/// Curated templates for:
/// 1. Street & Urban Night (2 templates, 7 shots)
/// 2. Coffee & Food Aesthetics (2 templates, 7 shots)
/// 3. Solo Travel & Landscapes (2 templates, 7 shots)
const List<CinemaTemplate> kUrbanCafeTravelTemplates = <CinemaTemplate>[
  // ── 1A. Midnight Rain Protagonist (Featured Hero) ──────────────────────────
  CinemaTemplate(
    id: 'tpl_midnight_rain',
    title: 'Midnight Rain Protagonist',
    subtitle: 'Wet neon asphalt, solitary pace, and dramatic anamorphic scale.',
    coverAsset: 'assets/images/scenes/midnight_rain.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/4433/4433-720.mp4',
    occasion: OccasionCategory.streetUrbanNight,
    difficulty: ShotDifficulty.intermediate,
    aspectRatio: CinemaAspectRatio.anamorphic239,
    primaryMoodId: 'tokyo_cyber',
    signatureMovement: MovementType.lowAngleTracking,
    editorialNote:
        'Shoot right after rain while signage still mirrors cleanly across dark pavement. Expose down -0.7 EV to preserve neon color density and keep skin silhouettes moody.',
    isFeaturedHero: true,
    shots: <ShotSpec>[
      ShotSpec(
        id: 'mrp_01',
        title: 'Reflection Wipe Open',
        logline: 'Clear a dark street corner to reveal a lone silhouette standing under neon.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.foregroundWipeReveal,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Waist Level / Level 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.neonNight,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Two-hand horizontal cradle, elbows clamped hard against ribs, knees soft and wide.',
          startPosition:
              '20cm behind a dark pillar or shopframe edge so 80% of the lens is occluded in black.',
          movementPath:
              'Weight-shift smoothly from left foot to right over 4.5s until the subject occupies the right third.',
          endFrame:
              'Clean architectural edge out of frame left; subject backlight rim gleaming on right third.',
          quickChecklist: <String>[
            'Lock AE/AF on the illuminated storefront sign',
            'Drop exposure compensation to -0.7 EV',
            'Verify clean horizon before sliding out',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Unbothered midnight protagonist waiting for a train that already left.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stand still facing the neon window; hands deep in coat pockets.',
              hudBanner: 'CUE: HOLD STILL IN PROFILE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Tilt head slightly down, letting rainlight catch your cheekbone.',
              hudBanner: 'CUE SUBJECT: DROP CHIN SLOWLY',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.7,
              action: 'Exhale visibly through the mouth and shift weight onto the back heel.',
              hudBanner: 'CUE SUBJECT: EXHALE & SETTLE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hands in pockets, face the neon glass.',
            '2. At 2s, slowly dip your chin toward chest.',
            '3. Hold still and exhale softly at the end.',
          ],
        ),
        proTip:
            'Keep the foreground pillar completely unlit; a dark negative wipe blends seamlessly with a cross-cut or black intro.',
      ),
      ShotSpec(
        id: 'mrp_02',
        title: 'Knee-Level Stride Track',
        logline: 'Low parallel glide matching wet bootsteps and trench coat momentum.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.lowAngleTracking,
        durationSeconds: 5.0,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Knee Level / Tilt Up 12°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.neonNight,
        targetPitchDegrees: 12.0,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Invert phone so the lens array sits closest to the wet pavement; brace wrist softly.',
          startPosition:
              'Side-parallel 1.5m from subject, crouching comfortably with leading foot forward.',
          movementPath:
              'Track laterally heel-to-toe matching exact walking speed; avoid bouncing up at each step.',
          endFrame:
              'Coat hem slicing through reflected amber and cyan puddles across the lower third.',
          quickChecklist: <String>[
            'Switch to 0.5x Ultra Wide for exaggerated speed',
            'Pitch up 12° so neon signs crown the frame',
            'Keep elbows tucked and hips gliding flat',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Purposeful forward stride—do not rush and never glance toward the lens.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Start walking straight ahead with steady, measured 70% speed steps.',
              hudBanner: 'CUE: BEGIN STEADY STRIDE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.5,
              action: 'Adjust collar once with your near hand without breaking pace.',
              hudBanner: 'CUE SUBJECT: TOUCH COLLAR',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.3,
              action: 'Square shoulders slightly and lengthen stride into the crosswalk.',
              hudBanner: 'CUE SUBJECT: COMMIT THROUGH FRAME',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Walk straight at slow, confident pace.',
            '2. Mid-walk, casually adjust your collar.',
            '3. Keep eyes locked far ahead, never at lens.',
          ],
        ),
        proTip:
            'Shooting upside-down drops the lens an extra 14cm toward the puddle plane, doubling mirror reflections.',
      ),
      ShotSpec(
        id: 'mrp_03',
        title: '180° Crosswalk Orbit',
        logline: 'Sweeping half-circle around the subject turning city headlights into streaks.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.parallaxOrbit180,
        durationSeconds: 5.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Chest Level / Level 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.neonNight,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'tokyo_cyber',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Two-handed wide grip held slightly forward from sternum; lock center crosshair onto subject nose.',
          startPosition:
              'Standing at 9 o’clock relative to the subject at a 1.8m radius.',
          movementPath:
              'Side-step smoothly in a true semicircle from 9 o’clock through 6 o’clock to 3 o’clock.',
          endFrame:
              'Subject silhouette framed cleanly against approaching distant bokeh headlights.',
          quickChecklist: <String>[
            'Turn on Center Crosshair overlay',
            'Keep feet quiet—no ankle twist at midpoint',
            'Hold consistent 1.8m arm-to-subject radius',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Frozen focal point as the entire street revolves around them.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Pause at the curb edge, shoulders angled away from traffic.',
              hudBanner: 'CUE: FREEZE AT CURB',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Slowly turn chin 45° left toward distant storefront light.',
              hudBanner: 'CUE SUBJECT: TURN CHIN TO LIGHT',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.8,
              action: 'Hold gaze steady and blink once naturally as orbit completes.',
              hudBanner: 'CUE SUBJECT: HOLD STILL & BLINK',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Plant feet and freeze at the curb.',
            '2. Halfway through, turn head toward the light.',
            '3. Stay still until camera stops moving.',
          ],
        ),
        proTip:
            'Strong parallax needs two depth planes: position the subject at least 10m in front of distant neon signage.',
      ),
      ShotSpec(
        id: 'mrp_04',
        title: 'Silent Departure Pull-Back',
        logline: 'Lingering reverse glide abandoning the protagonist under an empty streetlamp.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.slowPullBackReveal,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Tilt Down 4°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.neonNight,
        targetPitchDegrees: -4.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Squared torso, both hands locked on phone cage edges; glance briefly behind to verify flat ground.',
          startPosition:
              'Medium close-up roughly 1.2m directly behind the subject’s right shoulder.',
          movementPath:
              'Glide slowly backward for 5 measured steps, letting the glowing lamp pool swallow the frame.',
          endFrame:
              'Wide isolating tableau with subject small inside the negative shadow of the street.',
          quickChecklist: <String>[
            'Confirm zero curbs or bollards behind you',
            'Maintain straight rear toe-to-heel roll',
            'Hold final frame motionless for 0.8s',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Quiet closure beat—stepping from shadow directly into the warm sodium cone.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Face away from the camera, shoulders relaxed.',
              hudBanner: 'CUE: HOLD BACK TO LENS',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.8,
              action: 'Take two slow steps straight toward the illuminated intersection.',
              hudBanner: 'CUE SUBJECT: WALK INTO LIGHT',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.8,
              action: 'Stop cleanly under the pool of light without looking back.',
              hudBanner: 'CUE SUBJECT: STOP UNDER LAMP',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Face away from the camera, relaxed.',
            '2. Take two slow steps into the pool of light.',
            '3. Stop under the lamp—do not look back.',
          ],
        ),
        proTip:
            'Let your subject walk forward while you pull back at the same pace to multiply perceived loneliness fast.',
      ),
    ],
  ),

  // ── 1B. Editorial Street Walk ──────────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_editorial_street',
    title: 'Editorial Street Walk',
    subtitle: 'Architectural shadows, crisp whip transitions, and magazine posture.',
    coverAsset: 'assets/images/scenes/editorial_street.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/49878/49878-720.mp4',
    occasion: OccasionCategory.streetUrbanNight,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.vertical9x16,
    primaryMoodId: 'moody_emerald',
    signatureMovement: MovementType.whipPanTransition,
    editorialNote:
        'Built for vertical lookbooks and quick city reels. Pair concrete colonnades or crosswalk stripes with a confident 1-2-3 shot rhythm.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'esw_01',
        title: 'Concrete Dutch Lock',
        logline: 'Canted geometric hero frame turning high-rise lines into diagonal tension.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.dutchTiltLock,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Low Chest / Dutch +14°',
        angleCategory: AngleCategory.dutchRoll,
        lightingCondition: LightingCondition.hardBacklight,
        targetRollDegrees: 14.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Plant feet wide, tilt rig clockwise until the amber HUD horizon snaps onto +14°.',
          startPosition:
              '2.2m ahead of subject aligned with a strong vertical building corner.',
          movementPath:
              'Subtle 30cm forward lean without altering the locked roll angle.',
          endFrame:
              'Sharp diagonal roofline bisecting frame behind the subject’s shoulder.',
          quickChecklist: <String>[
            'Watch the gyro horizon lock to +14° amber',
            'Keep architectural verticals clean, no warp',
            'Hold breath during the final 1.5s',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Editorial campaign stance: composed, slightly detached, sharp silhouette.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold clean contrapposto stance leaning near the stone wall.',
              hudBanner: 'CUE: HOLD STANCE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Turn gaze sharply across frame left as if spotting someone.',
              hudBanner: 'CUE SUBJECT: SNAP GAZE LEFT',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.8,
              action: 'Push off wall and begin stepping past the lens.',
              hudBanner: 'CUE SUBJECT: STEP OFF WALL',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Stand sharp with one shoulder near wall.',
            '2. At 1.5s, look crisply off to the left.',
            '3. Push off and step forward to exit.',
          ],
        ),
        proTip:
            'Only use a Dutch angle when the frame has bold linear architecture—otherwise it reads accidental.',
      ),
      ShotSpec(
        id: 'esw_02',
        title: 'Crosswalk Whip Cut',
        logline: 'Crisp rotational whip exiting the street sign straight into the next look.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.whipPanTransition,
        durationSeconds: 3.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Chest Level / Level 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.overcastSoft,
        speed: MovementSpeed.whipFast,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Use your hips like a tripod fluid head—wrists frozen straight, elbows welded in.',
          startPosition:
              'Centered facing the subject stepping into the crosswalk stripe.',
          movementPath:
              'Hold steady 1.8s, then rotate trunk rapidly 90° right during the final 0.5s.',
          endFrame:
              'Clean horizontal motion blur ready to match-cut into Shot 03.',
          quickChecklist: <String>[
            'Use 1/50s or natural motion blur (avoid fast shutter)',
            'Pivot cleanly from waist, never wrists',
            'Keep vertical tilt dead flat through the whip',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Effortless runway pace crossing left-to-right directly toward the whip exit.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Walk naturally into frame right on the white stripe.',
              hudBanner: 'CUE: ENTER CROSSWALK',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.4,
              action: 'Swing arms loosely and toss sunglasses/bag strap over shoulder.',
              hudBanner: 'CUE SUBJECT: NATURAL ACCESSORY MOVE',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.3,
              action: 'Hold forward walk straight as camera whips past right.',
              hudBanner: 'CUE SUBJECT: KEEP WALKING',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Enter crosswalk at confident walking speed.',
            '2. Mid-frame, lightly adjust bag or glasses.',
            '3. Keep walking—don’t react to the camera spin.',
          ],
        ),
        proTip:
            'Start the whip pan in the exact same direction the subject walks for an invisible speed-ramp edit.',
      ),
      ShotSpec(
        id: 'esw_03',
        title: 'Facade Jib Rise',
        logline: 'Vertical boom rising from designer sneakers up through neon skyline.',
        occasion: OccasionCategory.streetUrbanNight,
        movementType: MovementType.craneJibTiltUp,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Ankle -> Eye Level / +20°',
        angleCategory: AngleCategory.craneVertical,
        lightingCondition: LightingCondition.neonNight,
        targetPitchDegrees: 18.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Deep balanced squat; cradle phone vertically with both thumbs anchored near center.',
          startPosition:
              'Lens 30cm off the pavement aimed tightly at the subject’s heels.',
          movementPath:
              'Stand smoothly using quads while feathering top edge backward to trace full silhouette.',
          endFrame:
              'Subject eyes on upper third with illuminated cornice framing above.',
          quickChecklist: <String>[
            'Start fully settled at bottom height before rolling',
            'Keep rise cadence smooth with zero knee snap',
            'Finish with level head-space margin above hair',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Grounding pause letting the camera climb up your silhouette to reveal expression.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Shift front toe once cleanly to settle into frame.',
              hudBanner: 'CUE: SETTLE STANCE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.6,
              action: 'Meet the camera height with a calm upward chin lift.',
              hudBanner: 'CUE SUBJECT: LIFT CHIN TO HORIZON',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.9,
              action: 'Give a quiet half-second glance into lens, then drift away.',
              hudBanner: 'CUE SUBJECT: BRIEF EYE CONTACT',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Tap front shoe subtly as shot begins.',
            '2. Lift chin calmly toward the skyline.',
            '3. Catch lens for half a beat, then look away.',
          ],
        ),
        proTip:
            'Keep a single bright background sign centered above the head so the tilt lands on a strong visual reward.',
      ),
    ],
  ),

  // ── 2A. Golden Hour Coffee Ritual ──────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_coffee_ritual',
    title: 'Golden Hour Coffee Ritual',
    subtitle: 'Raking morning window light, rising espresso steam, and quiet craft.',
    coverAsset: 'assets/images/scenes/coffee_ritual.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/41865/41865-720.mp4',
    occasion: OccasionCategory.coffeeFoodAesthetics,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.vertical9x16,
    primaryMoodId: 'kodak_2383',
    signatureMovement: MovementType.dollyPushIn,
    editorialNote:
        'Always seat the subject 90° to the window so hard side light sculpts steam plumes against dark interior shadows.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'gcr_01',
        title: 'Overhead Table Glide',
        logline: 'True 90° flat-lay drifting over ceramic cup, notebook, and warm sunbeams.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.overheadFlatLayGlide,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Nadir 90° Overhead',
        angleCategory: AngleCategory.overheadNadir,
        lightingCondition: LightingCondition.windowDiffused,
        targetPitchDegrees: -90.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Stand tall alongside table, forearms parallel to tabletop, wrists locked flat.',
          startPosition:
              'Directly over the left edge of the wooden table clearing the café chair.',
          movementPath:
              'Glide 45cm laterally from left to right using pure shoulder hinge rotation.',
          endFrame:
              'Cup centered dead inside the warm diagonal sunlight slash across wood grain.',
          quickChecklist: <String>[
            'Clean table crumbs and align cup handle 4 o’clock',
            'Watch overhead shadow so phone never crosses cup',
            'Use 1x lens to keep tabletop lines straight',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Only hands enter frame—slow, intentional café ritual movements.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Keep hands just outside the bottom border holding spoon ready.',
              hudBanner: 'CUE: HANDS STANDBY',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.4,
              action: 'Reach gently inward and rotate the ceramic saucer 15° clockwise.',
              hudBanner: 'CUE SUBJECT: TURN SAUCER',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.1,
              action: 'Rest fingertips lightly beside the handle and freeze.',
              hudBanner: 'CUE SUBJECT: REST FINGERS',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Wait with hands off the table edge.',
            '2. Slowly twist the saucer 15 degrees.',
            '3. Rest fingers calmly next to the handle.',
          ],
        ),
        proTip:
            'Slightly rotate the spoon and notebook off-axis by 10°—organic asymmetry reads warmer than sterile grids.',
      ),
      ShotSpec(
        id: 'gcr_02',
        title: 'Steam Backlight Push-In',
        logline: 'Intimate push closing in on rising coffee vapor and downward morning gaze.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Tabletop Eye Level / 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Seated across table with elbows planted flat on surface, sliding body smoothly forward.',
          startPosition:
              '80cm away on 2x Portrait lens compressing the window bokeh behind steam.',
          movementPath:
              'Push straight inward 22cm over 4.5s, tracking focus cleanly onto rim of cup.',
          endFrame:
              'Tight profile of eyelashes, warm ceramic rim, and bright golden wisps.',
          quickChecklist: <String>[
            'Tap-lock focus directly on the cup rim',
            'Drop exposure -0.3 EV so steam sparkles cleanly',
            'Slide wrists on cloth napkin for zero friction jitter',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Quiet first sip of the morning—unhurried breath before looking out the window.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Look down directly into the cup, cupping it softly with both hands.',
              hudBanner: 'CUE: GAZE INTO CUP',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Slowly lift eyes toward the window light—do not look at the lens.',
              hudBanner: 'CUE SUBJECT: EYES TO WINDOW',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.9,
              action: 'Offer a subtle exhale and barely-there smile.',
              hudBanner: 'CUE SUBJECT: SUBTLE EXHALE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold cup warm and look straight down.',
            '2. At 2s, lift eyes softly to the window.',
            '3. Exhale calmly—never look at the camera.',
          ],
        ),
        proTip:
            'A dark wall or jacket behind the backlit cup multiplies steam visibility tenfold on mobile sensors.',
      ),
      ShotSpec(
        id: 'gcr_03',
        title: 'Window Frame Wipe',
        logline: 'Soft lateral drift emerging from behind a brass lamp or chair edge.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.foregroundWipeReveal,
        durationSeconds: 3.8,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Seated Chest / 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.windowDiffused,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Crouch gently beside the adjacent table corner holding rig steady at chest height.',
          startPosition:
              'Tucked right behind a dark café chair back or plant leaf filling left edge.',
          movementPath:
              'Sway smoothly right across hips until full café vignette reveals.',
          endFrame:
              'Balanced two-third framing with sunlit glass on left and subject profile on right.',
          quickChecklist: <String>[
            'Check foreground leaf/chair blurs smoothly',
            'Avoid harsh window blowout using AE lock',
            'Match speed gently to Shot 02 pace',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Natural mid-morning moment turning a page while coffee sits warm nearby.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Read or rest elbows relaxed on wooden table.',
              hudBanner: 'CUE: RELAXED POSTURE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.6,
              action: 'Lift cup smoothly two inches toward chin.',
              hudBanner: 'CUE SUBJECT: LIFT CUP',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.0,
              action: 'Pause with rim right below lips watching street outside.',
              hudBanner: 'CUE SUBJECT: PAUSE & WATCH',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Sit naturally facing the warm window.',
            '2. Smoothly lift cup toward chin mid-shot.',
            '3. Pause and gaze softly out the glass.',
          ],
        ),
        proTip:
            'Keep foreground obstructions 15–25cm from the lens so they melt into creamy cinema bokeh instead of sharp edges.',
      ),
      ShotSpec(
        id: 'gcr_04',
        title: 'Quiet Sip Breath',
        logline: 'Unhurried handheld closer holding golden rim-light and natural room tone.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.handheldStaticBreath,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.vertical9x16,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.staticBreath,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Standing brace or elbow-locked hold; breathe evenly so micro-sway feels intimate, not shaky.',
          startPosition:
              '90cm off-axis looking across table corner.',
          movementPath:
              'Zero translation—hold clean composition while ambient light flickers.',
          endFrame:
              'Cup set back smoothly onto wooden table right on beat.',
          quickChecklist: <String>[
            'Confirm horizon reads 0.0° amber lock',
            'Record 1 extra second of clean room sound',
            'Keep background distractions clear of head',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Unhurried exhale closing out the sequence with genuine calm.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Take one genuine slow sip.',
              hudBanner: 'CUE: TAKE SLOW SIP',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.0,
              action: 'Lower cup silently onto saucer without clinking loudly.',
              hudBanner: 'CUE SUBJECT: SET CUP DOWN',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.3,
              action: 'Let shoulders drop 1cm on a quiet exhale.',
              hudBanner: 'CUE SUBJECT: DROP SHOULDERS',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Take one calm, unhurried sip.',
            '2. Set cup gently back onto the saucer.',
            '3. Exhale and let your shoulders relax.',
          ],
        ),
        proTip:
            'Micro-sound sells food & coffee cinema: capture the ceramic clink cleanly by muting phone notifications and standing close.',
      ),
    ],
  ),

  // ── 2B. Chef's Pass Flame & Plate ──────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_chefs_pass',
    title: "Chef's Pass Flame & Plate",
    subtitle: 'Tactile culinary heat, stainless steel reflections, and precision timing.',
    coverAsset: 'assets/images/scenes/chefs_pass.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/49231/49231-720.mp4',
    occasion: OccasionCategory.coffeeFoodAesthetics,
    difficulty: ShotDifficulty.intermediate,
    aspectRatio: CinemaAspectRatio.widescreen16x9,
    primaryMoodId: 'kodak_2383',
    signatureMovement: MovementType.parallaxOrbit180,
    editorialNote:
        'Shoot close at the pass before steam dies. Keep shutter speed steady and lock white balance near 3800K so copper pans glow naturally.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'cfp_01',
        title: 'Plating Nadir Glide',
        logline: 'Crisp overhead slide following final herb garnish onto dark stoneware.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.overheadFlatLayGlide,
        durationSeconds: 3.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Nadir 90° Overhead',
        angleCategory: AngleCategory.overheadNadir,
        lightingCondition: LightingCondition.ambientCandle,
        targetPitchDegrees: -90.0,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Lean cleanly over stainless pass with both forearms braced firmly away from heat vents.',
          startPosition:
              'Aligned directly above empty right plate margin.',
          movementPath:
              'Smooth linear glide left-to-right synced with tweezers lowering garnish.',
          endFrame:
              'Symmetric centered stoneware plate glowing warm under pass lamp.',
          quickChecklist: <String>[
            'Wipe lens clean of grease vapor before rolling',
            'Lock focus on stoneware texture',
            'Keep wrists strictly horizontal',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Chef hands operating with calm, surgical economy of motion.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Hold plating tweezers hovering 10cm above plate.',
              hudBanner: 'CUE: HOVER TWEEZERS',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.5,
              action: 'Place micro-herb delicately on top peak of dish.',
              hudBanner: 'CUE SUBJECT: DROP GARNISH',
            ),
            TimedSubjectCue(
              timestampSeconds: 2.7,
              action: 'Retract hands smoothly completely off-frame.',
              hudBanner: 'CUE SUBJECT: CLEAR PLATE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hover tweezers slightly above plate.',
            '2. Place garnish smoothly at 1.5s.',
            '3. Pull hands cleanly out of frame.',
          ],
        ),
        proTip:
            'Matte dark ceramics absorb overhead glare and let bright sauce gloss pop dramatically.',
      ),
      ShotSpec(
        id: 'cfp_02',
        title: 'Pass Heat Orbit',
        logline: 'Arcing parallax around sizzling cast iron with warm kitchen lights sliding behind.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.parallaxOrbit180,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Counter Level / +6°',
        angleCategory: AngleCategory.lowAngle,
        lightingCondition: LightingCondition.ambientCandle,
        targetPitchDegrees: 6.0,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Tight core, lens skimming 12cm above stainless edge at fixed 55cm radius from dish.',
          startPosition:
              'Front-left corner of plate using warm hanging bulb directly behind.',
          movementPath:
              'Swing smoothly 120°–180° keeping hero dish pinned dead center.',
          endFrame:
              'Glossy sauce highlight gleaming straight down the counter perspective.',
          quickChecklist: <String>[
            'Enable Center Crosshair to lock dish pivot',
            'Drop exposure -0.5 EV for rich flame/oil highlights',
            'Keep consistent distance so focus stays tack sharp',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Chef finishing dish with warm oil or cracked pepper inside moving parallax.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Tilt spoon smoothly ready at frame edge.',
              hudBanner: 'CUE: SPOON READY',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.9,
              action: 'Drizzle glossy glaze in one continuous figure-eight.',
              hudBanner: 'CUE SUBJECT: DRIZZLE GLAZE',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.6,
              action: 'Step cleanly back so plate rests solo under warm spot.',
              hudBanner: 'CUE SUBJECT: CLEAR TO BACKGROUND',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold spoon loaded just out of frame.',
            '2. Pour one slow ribbon across the dish.',
            '3. Step smoothly back as plate glistens.',
          ],
        ),
        proTip:
            'Always film pours and drizzles at 60fps so you can conform to buttery 24fps slow motion if desired.',
      ),
      ShotSpec(
        id: 'cfp_03',
        title: 'Steam Pull-Back Service',
        logline: 'Measured retreat revealing the finished plate sliding toward the dining room.',
        occasion: OccasionCategory.coffeeFoodAesthetics,
        movementType: MovementType.slowPullBackReveal,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Eye Level / -4°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.ambientCandle,
        targetPitchDegrees: -4.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Plant feet perpendicular to counter, smoothly shift weight backward on heels.',
          startPosition:
              'Close over edge of gleaming plate 45cm away.',
          movementPath:
              'Steady 3-step retreat opening full pass geometry and chef silhouette.',
          endFrame:
              'Wide kitchen choreography with steaming dish sharp in foreground.',
          quickChecklist: <String>[
            'Double check behind you before stepping back',
            'Keep vertical framing steady on chef’s shoulders',
            'Hold final half-second cleanly',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Quiet pride of completion—wipe counter edge once, then look out into dining room.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Slide plate forward 10cm toward lens along pass.',
              hudBanner: 'CUE: PUSH PLATE FORWARD',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.8,
              action: 'Tuck kitchen towel over shoulder and stand upright.',
              hudBanner: 'CUE SUBJECT: STAND UPRIGHT',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.2,
              action: 'Nod subtly toward server off-camera.',
              hudBanner: 'CUE SUBJECT: QUIET NOD',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Push finished plate gently forward.',
            '2. Stand tall and tuck towel casually.',
            '3. Give one calm nod out into the room.',
          ],
        ),
        proTip:
            'Keep a warm tungsten bulb between camera and chef’s back shoulder to separate dark aprons from the kitchen wall.',
      ),
    ],
  ),

  // ── 3A. Ridge Horizon Scale Reveal ─────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_ridge_horizon',
    title: 'Ridge Horizon Scale Reveal',
    subtitle: 'Monumental open terrain, quiet solo posture, and sweeping anamorphic air.',
    coverAsset: 'assets/images/scenes/ridge_horizon.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/4132/4132-720.mp4',
    occasion: OccasionCategory.soloTravelLandscapes,
    difficulty: ShotDifficulty.intermediate,
    aspectRatio: CinemaAspectRatio.anamorphic239,
    primaryMoodId: 'vintage_16mm',
    signatureMovement: MovementType.slowPullBackReveal,
    editorialNote:
        'Resist centering the traveler too large—cinema landscapes hit hardest when the human figure occupies less than 12% of total frame height.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'rhs_01',
        title: 'Summit Horizon Rise',
        logline: 'Jib upward past wind-bent grass unveiling the ridge and solitary traveler.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.craneJibTiltUp,
        durationSeconds: 5.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Ground -> Chest / +10°',
        angleCategory: AngleCategory.craneVertical,
        lightingCondition: LightingCondition.goldenHour,
        targetPitchDegrees: 10.0,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Kneel securely in gravel, both hands anchored high along phone edges for wind stability.',
          startPosition:
              '15cm behind tall grass or dark boulder lip blocking the lower valley.',
          movementPath:
              'Rise steadily from knee height to overhead while leveling horizon directly on top third.',
          endFrame:
              'Dramatic golden valley expanding below the lone ridge silhouette.',
          quickChecklist: <String>[
            'Shield mic port from direct wind gusts',
            'Lock focus on distant ridge, not foreground grass',
            'Track horizon leveler straight to 0.0° amber',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Tiny grounded explorer drinking in quiet altitude.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Face straight into valley wind, arms relaxed beside pack straps.',
              hudBanner: 'CUE: FACE THE VALLEY',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.6,
              action: 'Rest both hands on backpack shoulder straps and lift chin.',
              hudBanner: 'CUE SUBJECT: GRIP PACK STRAPS',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.5,
              action: 'Hold rock-still while wind moves clothing naturally.',
              hudBanner: 'CUE SUBJECT: HOLD SILHOUETTE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Stand facing straight out into the view.',
            '2. Mid-shot, grip your backpack straps.',
            '3. Stay still—let wind do the movement.',
          ],
        ),
        proTip:
            'Crossing a dark foreground crest converts an ordinary handheld lift into a convincing aerial drone reveal.',
      ),
      ShotSpec(
        id: 'rhs_02',
        title: 'Vast Scale Retreat',
        logline: 'Patient rearward pullback shrinking the traveler inside sweeping sky.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.slowPullBackReveal,
        durationSeconds: 5.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Two-handed sternum brace; pre-walk 6 paces backward on flat trail before pressing Record.',
          startPosition:
              'Medium frame showing jacket texture and mountain rim.',
          movementPath:
              'Glide steadily back keeping traveler planted inside center-lower rule-of-thirds intersection.',
          endFrame:
              'Minimalist horizon slice with huge warm sky occupying upper 65%.',
          quickChecklist: <String>[
            'Scout footing behind you—never step blindly near edges',
            'Use Rule of Thirds overlay for sky balance',
            'Lock exposure -0.5 EV for cloud highlight texture',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Slow contemplative pause staring out toward far ridges.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Look softly toward horizon right.',
              hudBanner: 'CUE: GAZE RIGHT HORIZON',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.5,
              action: 'Turn head unhurriedly toward opposite valley ridge.',
              hudBanner: 'CUE SUBJECT: SWEEP GAZE LEFT',
            ),
            TimedSubjectCue(
              timestampSeconds: 4.5,
              action: 'Take one quiet half-step closer to the view.',
              hudBanner: 'CUE SUBJECT: STEP FORWARD',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Begin looking gently to the right ridge.',
            '2. Slowly pan your eyes across to the left.',
            '3. Take one small calm step forward.',
          ],
        ),
        proTip:
            'Wear a single contrasting outer shell (burnt orange, cream, or dark slate) to read effortlessly against desaturated terrain.',
      ),
      ShotSpec(
        id: 'rhs_03',
        title: 'Trail Ridge Push-In',
        logline: 'Forward glide along narrow path closing tightly onto determined stride.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Waist Level / Tilt Up 5°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.hardBacklight,
        targetPitchDegrees: 5.0,
        speed: MovementSpeed.measuredPace,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'kodak_2383',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Ninja crouch holding phone smoothly at waist level tracking ahead directly along trail center.',
          startPosition:
              '4m directly behind traveler on sunlit dusty track.',
          movementPath:
              'Glide briskly forward closing half the distance across 4.5s.',
          endFrame:
              'Warm backlit dust haze haloing jacket shoulders and backpack silhouette.',
          quickChecklist: <String>[
            'Time shot with low sun straight behind traveler',
            'Keep horizon razor-level',
            'Use gentle heel-to-toe roll on uneven gravel',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Focused solo hiker climbing cleanly into bright backlit air.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Begin steady uphill stride kicking light dust.',
              hudBanner: 'CUE: WALK INTO SUN',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.3,
              action: 'Brush hair or adjust cap brim once in profile.',
              hudBanner: 'CUE SUBJECT: TOUCH CAP/HAIR',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.9,
              action: 'Hold shoulders broad as trail bends toward crest.',
              hudBanner: 'CUE SUBJECT: KEEP CLIMBING',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Walk steadily straight toward the sunlight.',
            '2. Mid-way, casually brush hair or hat brim.',
            '3. Keep stride strong all the way off-crest.',
          ],
        ),
        proTip:
            'Backlight through dust or mist turns even dry dirt trails into effortless volumetric film lighting.',
      ),
      ShotSpec(
        id: 'rhs_04',
        title: 'Still Compass Breath',
        logline: 'Quiet locked observation letting clouds and silhouette breathe in silence.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.handheldStaticBreath,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.anamorphic239,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.goldenHour,
        speed: MovementSpeed.staticBreath,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Brace elbows onto rock or pack strap; breathe softly through nose.',
          startPosition:
              'Off-shoulder telephoto frame compressing far peaks straight behind cheek.',
          movementPath:
              'Pure stillness—let foreground light and hair carry all energy.',
          endFrame:
              'Lingering painterly portrait frame held cleanly into fade-out.',
          quickChecklist: <String>[
            'Use 2x lens to pull distant mountains closer',
            'Lock focus on subject cheek outline',
            'Hold zero pan jitter for full 4.5s',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Final peaceful realization of arriving somewhere quiet.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stand completely still in crisp side profile.',
              hudBanner: 'CUE: HOLD PROFILE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.0,
              action: 'Close eyes gently for one deep breath.',
              hudBanner: 'CUE SUBJECT: CLOSE EYES',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.6,
              action: 'Open eyes back onto horizon with calm ease.',
              hudBanner: 'CUE SUBJECT: OPEN TO HORIZON',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Hold crisp side profile facing the peaks.',
            '2. Close your eyes for one deep slow breath.',
            '3. Open calmly back toward the horizon.',
          ],
        ),
        proTip:
            'Shooting the final portrait at 2x stacks mountain ridges closer behind the subject like classic 85mm cinema.',
      ),
    ],
  ),

  // ── 3B. Transit Window Solitude ────────────────────────────────────────────
  CinemaTemplate(
    id: 'tpl_transit_solitude',
    title: 'Transit Window Solitude',
    subtitle: 'Passing train reflections, quiet glass geometry, and nostalgic rhythm.',
    coverAsset: 'assets/images/scenes/transit_window.jpg',
    previewVideoUrl: 'https://assets.mixkit.co/videos/1622/1622-720.mp4',
    occasion: OccasionCategory.soloTravelLandscapes,
    difficulty: ShotDifficulty.essential,
    aspectRatio: CinemaAspectRatio.widescreen16x9,
    primaryMoodId: 'moody_emerald',
    signatureMovement: MovementType.handheldStaticBreath,
    editorialNote:
        'Seat the subject right against the glass so passing sunlight pulses naturally across their face while window mullions create crisp graphic frames.',
    shots: <ShotSpec>[
      ShotSpec(
        id: 'tws_01',
        title: 'Mullion Wipe Window',
        logline: 'Subtle slide past seat headrest revealing profile layered in passing glass reflection.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.foregroundWipeReveal,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Seated Eye Level / 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.windowDiffused,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.main1x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Brace forearm across opposite seat backrest to dampen train vibration.',
          startPosition:
              'Half-hidden behind dark aisle seat wing.',
          movementPath:
              'Gentle 20cm lateral reveal moving cleanly into open corridor sightline.',
          endFrame:
              'Traveler resting cheek lightly near window glass, reflection layered over landscape.',
          quickChecklist: <String>[
            'Drop exposure -0.7 EV to hold outside scenery',
            'Lock focus on subject eye reflection',
            'Keep wrists supple against rail bumps',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Unwinding traveler watching telephone poles sweep rhythmically across glass.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Rest forehead/cheek gently near window frame.',
              hudBanner: 'CUE: REST BY GLASS',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.1,
              action: 'Blink slowly as light flashes across cheek.',
              hudBanner: 'CUE SUBJECT: NATURAL SLOW BLINK',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.7,
              action: 'Slip wired earphones slightly lower with one finger.',
              hudBanner: 'CUE SUBJECT: ADJUST EARPHONE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Lean gently close to the window pane.',
            '2. Let passing landscape hold your gaze.',
            '3. Lightly touch earphone or collar at end.',
          ],
        ),
        proTip:
            'Exposure compensation down -0.7 EV turns bland bright skies into painterly teal glass reflections.',
      ),
      ShotSpec(
        id: 'tws_02',
        title: 'Corridor Depth Push',
        logline: 'Slow forward push straight down symmetrical carriage aisle toward sunlit door.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.dollyPushIn,
        durationSeconds: 4.0,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Chest Symmetry / 0°',
        angleCategory: AngleCategory.chestLevel,
        lightingCondition: LightingCondition.overcastSoft,
        speed: MovementSpeed.slowGlide,
        focalHint: FocalLengthHint.ultraWide05x,
        recommendedMoodId: 'moody_emerald',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'One-point symmetry check: center aisle strip directly down middle crosshair.',
          startPosition:
              'Standing squared squarely inside middle carriage gap.',
          movementPath:
              'Take 3 quiet steps forward keeping vertical rails dead parallel.',
          endFrame:
              'Subject rising smoothly in distance framed inside glass door rectangle.',
          quickChecklist: <String>[
            'Align horizon lock precisely to 0.0°',
            'Use Grid overlay to center vertical door frame',
            'Walk heel-to-toe absorbing rail sway',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Quiet departure carrying one weekender bag toward the platform light.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stand squared near carriage exit facing away.',
              hudBanner: 'CUE: HOLD AT DOOR',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 1.9,
              action: 'Adjust bag strap cleanly across right shoulder.',
              hudBanner: 'CUE SUBJECT: SET BAG STRAP',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.3,
              action: 'Look softly through glass door toward platform.',
              hudBanner: 'CUE SUBJECT: LOOK OUT GLASS',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Face away squarely toward carriage door.',
            '2. Smoothly lift bag strap over shoulder.',
            '3. Wait quietly looking out the window.',
          ],
        ),
        proTip:
            'Center-point architectural symmetry is the fastest shortcut to unmistakable Wes Anderson / Wong Kar-wai cinema framing.',
      ),
      ShotSpec(
        id: 'tws_03',
        title: 'Reflection Breath Lock',
        logline: 'Lingering close-up holding quiet window double-exposure.',
        occasion: OccasionCategory.soloTravelLandscapes,
        movementType: MovementType.handheldStaticBreath,
        durationSeconds: 4.5,
        aspectRatio: CinemaAspectRatio.widescreen16x9,
        cameraAngle: 'Eye Level / Level 0°',
        angleCategory: AngleCategory.eyeLevel,
        lightingCondition: LightingCondition.windowDiffused,
        speed: MovementSpeed.staticBreath,
        focalHint: FocalLengthHint.portrait2x,
        recommendedMoodId: 'vintage_16mm',
        operatorGuide: OperatorGuide(
          stanceAndGrip:
              'Plant elbow on window ledge right beside frame edge for steady micro-movement.',
          startPosition:
              'Diagonal angle catching both eyes and glass reflection simultaneously.',
          movementPath:
              'Static hold with organic breathing through entire take.',
          endFrame:
              'Dusk glow softly bathing skin and outer window reflection.',
          quickChecklist: <String>[
            'Clean smudges off the camera lens first',
            'Lock focus on the reflected iris, not dirt on glass',
            'Wait silently for ambient rail hum',
          ],
        ),
        subjectGuide: SubjectGuide(
          characterBrief:
              'Unfiltered quiet interior thought before the next station arrives.',
          timedCues: <TimedSubjectCue>[
            TimedSubjectCue(
              timestampSeconds: 0.0,
              action: 'Stare softly out through passing trees.',
              hudBanner: 'CUE: SOFT WINDOW GAZE',
              triggerHaptic: false,
            ),
            TimedSubjectCue(
              timestampSeconds: 2.2,
              action: 'Trace one fingertip lightly along cold window edge.',
              hudBanner: 'CUE SUBJECT: TOUCH GLASS EDGE',
            ),
            TimedSubjectCue(
              timestampSeconds: 3.8,
              action: 'Exhale gently; tiny cloud fogs lower glass.',
              hudBanner: 'CUE SUBJECT: WARM EXHALE',
            ),
          ],
          talentCueCardSteps: <String>[
            '1. Gaze quietly at passing buildings.',
            '2. Lightly trace the cool edge of glass.',
            '3. Exhale calmly as the frame ends.',
          ],
        ),
        proTip:
            'Shooting obliquely into train windows eliminates lens flare and lets outside trees paint softly across skin.',
      ),
    ],
  ),
];
