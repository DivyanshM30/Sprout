# Task 3: Drop-Off Problem Diagnosis (Kids Leave after 2 Mins)

### 1. What to Investigate First
* **Technical Performance:** Check cold start latency, loading spinners, or crashes on budget/mid-range Android devices.
* **Onboarding Friction:** Look for parental gates, text-heavy instructions, or account setups blocking immediate play.
* **Interactive Dead-Ends:** Identify if children are getting stuck on screens with no obvious tap targets or guidance.

### 2. What to Build or Test
* **Add Minimal Event Logging:** Track `screen_view` duration, tap coordinates (to spot rage-clicking), and drop-off points using Firebase Analytics.
* **Build an Auto-Guidance Cue:** If no interaction occurs for 7 seconds, trigger a visual wiggle animation or a friendly audio prompt (e.g., *"Tap the shiny seed!"*).
* **Remove Text Blocks:** Replace all written instructions with voiceovers and hand-pointer gestures.

### 3. How to Measure Success
* **Primary Metric:** Increase in average session duration past the 2-minute mark (target: 5+ minutes).
* **Secondary Metric:** Completion rate of the first onboarding loop.
* **Qualitative Signal:** Run a 5-user corridor test with local kids (ages 3–5) to observe where they lose attention or get frustrated.
