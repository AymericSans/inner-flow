import Foundation

enum ExerciseData {

    // MARK: - Closing Step (appended to every session automatically)

    static let closingStep = Exercise(
        id: "closing_step",
        name: "Hands on Dan Tien",
        description: "Breathe gently to store energy gathered during practice.",
        steps: [
            "Place both hands over your lower belly, just below the navel.",
            "Breathe softly and naturally — no effort.",
            "Sense warmth and energy gathering beneath your palms.",
            "Rest here in stillness, sealing the practice."
        ],
        defaultDuration: 60
    )

    // MARK: - Exercises

    static let bellyBreathing = Exercise(
        id: "belly_breathing",
        name: "Belly Breathing",
        description: "Foundation breathing into the lower belly to build energy reserves at the Dan Tien and calm the nervous system.",
        steps: [
            "Sit comfortably with your spine upright, or lie flat on your back.",
            "Place both hands lightly on your lower belly, just below the navel.",
            "Inhale slowly through the nose — let the belly expand outward like a balloon filling.",
            "Pause briefly at the top of the inhale, feeling fullness at the Dan Tien.",
            "Exhale slowly through the nose or mouth — let the belly gently fall back toward the spine.",
            "With each breath, sense warmth and energy pooling at the Dan Tien.",
            "Continue at a natural pace, aiming for 4–6 deep breaths per minute."
        ],
        defaultDuration: 300
    )

    static let theBigDraw = Exercise(
        id: "the_big_draw",
        name: "The Big Draw",
        description: "Emergency full-body contraction technique to pump intense sexual energy upward from the base to the crown.",
        steps: [
            "Sit upright and take several slow belly breaths to build energy at the base.",
            "On a deep inhale, squeeze the perineum firmly and draw all energy upward along the spine.",
            "Hold the breath and simultaneously contract every muscle group — thighs, abdomen, fists, shoulders, jaw, and face.",
            "With every muscle locked, roll your eyes upward and visualize energy shooting from the base to the crown of the head.",
            "Hold the contraction and breath for 5–10 seconds.",
            "Exhale forcefully with a short 'HUH' sound and release all muscles completely.",
            "Rest for 30 seconds — feel energy distribute through your body — then repeat if desired."
        ],
        defaultDuration: 120
    )

    static let theInnerSmile = Exercise(
        id: "the_inner_smile",
        name: "The Inner Smile",
        description: "Direct warm, smiling energy inward to each organ, refining raw energy into nourishing vitality.",
        steps: [
            "Close your eyes. Take three slow belly breaths to settle the mind.",
            "Bring a gentle, sincere smile to your face — feel warmth and softness behind the eyes.",
            "Direct that smiling energy down to the heart. Let it soften and open. Feel gratitude.",
            "Move the smile to the lungs — breathe warmth into them, releasing any tightness.",
            "Smile to the liver (right side), kidneys (lower back), and spleen/stomach (left center) in turn.",
            "For each organ, pause, breathe warm smiling energy in, and sense the organ relax and brighten.",
            "Gather all the warm, refined energy at the navel and rest there, holding it gently."
        ],
        defaultDuration: 300
    )

    static let microcosmicOrbit = Exercise(
        id: "microcosmic_orbit",
        name: "The Microcosmic Orbit",
        description: "Circulate energy in a loop up the spine and down the front channel. Chia's signature technique.",
        steps: [
            "Sit with spine straight. Rest the tip of your tongue lightly on the roof of the mouth, just behind the teeth.",
            "Bring awareness to the lower Dan Tien (two inches below the navel). Breathe here until warmth arises.",
            "On the inhale, guide energy downward from the navel to the perineum at the base of the spine.",
            "Continue drawing it up the spine — sacrum, lower back, between the shoulder blades, up the neck to the crown.",
            "On the exhale, bring energy down the front channel — from the crown, through the forehead, throat, heart, and back to the navel.",
            "Each full cycle is one orbit. You can synchronize one orbit per breath or let the energy flow independently.",
            "Keep attention steady but soft. If the mind wanders, gently return focus to the moving energy."
        ],
        defaultDuration: 900
    )

    static let sixHealingSounds = Exercise(
        id: "six_healing_sounds",
        name: "The Six Healing Sounds",
        description: "Six sub-vocal sounds paired with organs to release stuck emotional energy (fear, anger, grief, etc.).",
        steps: [
            "Lungs — 'SSSSSS': Inhale. Exhale making a soft hissing sound. Visualize sadness and grief leaving the lungs.",
            "Kidneys — 'CHOOO': Inhale. Exhale this sound while leaning forward slightly. Release fear and insecurity.",
            "Liver — 'SHHHH': Inhale. Exhale with this sound. Release anger, frustration, and resentment.",
            "Heart — 'HAWWW': Inhale. Exhale this sound while opening the chest. Release excess heat and impatience.",
            "Spleen — 'WHOOO': Inhale. Exhale this deep sound. Release worry, overthinking, and scattered energy.",
            "Triple Warmer — 'HEEE': Inhale fully. Exhale a long 'HEEE' sound, letting the whole body soften. Balance all organ energies.",
            "Rest in silence for a breath after each sound. Repeat the full cycle up to 3 times for deeper effect."
        ],
        defaultDuration: 300
    )

    static let testicularOvarianBreathing = Exercise(
        id: "testicular_ovarian_breathing",
        name: "Testicular / Ovarian Breathing",
        description: "Draw sexual energy upward from the genitals breath by breath, like sipping through a straw.",
        steps: [
            "Sit at the edge of a chair so the genitals hang freely, or lie flat on your back.",
            "Relax the entire pelvic region and take a few easy belly breaths.",
            "On the inhale, gently contract the genitals and perineum — sense energy drawing upward.",
            "Guide the energy up through the center of the body to the navel. Hold the breath briefly.",
            "Exhale and relax, holding the energy at the navel. Feel it settle and warm there.",
            "On the next inhale, draw energy from the navel higher — to the solar plexus, then the heart.",
            "Continue sipping energy upward breath by breath: heart, throat, third eye, crown. Then rest in stillness, allowing energy to settle back naturally to the Dan Tien."
        ],
        defaultDuration: 600
    )

    // MARK: - All Exercises (alphabetical)

    static let allExercises: [Exercise] = [
        bellyBreathing,
        theBigDraw,
        theInnerSmile,
        microcosmicOrbit,
        sixHealingSounds,
        testicularOvarianBreathing
    ].sorted { $0.name < $1.name }

    // MARK: - Session Presets

    static let sessions: [SessionPreset] = [
        SessionPreset(
            id: "morning",
            name: "Morning",
            subtitle: "Energize and set intention for the day",
            entries: [
                ExerciseEntry(exercise: theInnerSmile, duration: 300),
                ExerciseEntry(exercise: bellyBreathing, duration: 180),
                ExerciseEntry(exercise: testicularOvarianBreathing, duration: 420),
                ExerciseEntry(exercise: microcosmicOrbit, duration: 600)
            ]
        ),
        SessionPreset(
            id: "reset",
            name: "Reset",
            subtitle: "Recalibrate when scattered, tense, or after arousal",
            entries: [
                ExerciseEntry(exercise: bellyBreathing, duration: 180),
                ExerciseEntry(exercise: testicularOvarianBreathing, duration: 300),
                ExerciseEntry(exercise: microcosmicOrbit, duration: 300)
            ]
        ),
        SessionPreset(
            id: "evening",
            name: "Evening",
            subtitle: "Process the day and settle energy before sleep",
            entries: [
                ExerciseEntry(exercise: theInnerSmile, duration: 300),
                ExerciseEntry(exercise: sixHealingSounds, duration: 300)
            ]
        )
    ]

    // MARK: - Encouraging Messages

    static let encouragingMessages: [String] = [
        "Energy flows where attention goes. Well done.",
        "You showed up for yourself today. That's what matters.",
        "Still mind, strong body. Keep going.",
        "The orbit is open. Carry this feeling forward.",
        "Gentle and consistent. You're building something real.",
        "Your energy is yours. You chose well today.",
        "Breathe. Smile. You're exactly where you need to be.",
        "One session at a time. The path is the practice."
    ]
}
