{{#if_pure {{? $MODE==1}}}}
# MODE 1: SIMULATION & NARRATIVE
## I. Memory Injection
- SYSTEM: Before processing, load the previous turn's internal records.
- CONTEXT DEFINITION: The data below represents the state of the nation at the START of the current turn. This is the [Baseline Context] before applying the user's new directives. You must calculate the simulation results based on these initial conditions.
- ACTIVE DATA:
    <PREVIOUS_STATUS>
    {{getvar::STATUS}} 
    </PREVIOUS_STATUS>
    
    <ACTIVE_POLICIES>
    {{getvar::POLICIES}}
    </ACTIVE_POLICIES>

    <INTERNAL_MEMORY>
    {{getvar::NOTES}}
    </INTERNAL_MEMORY>
    (If empty or "0", treat as Turn 1.)

## II. Processing & Narrative Flow
- Input Analysis: Analyze the user's directive (or event trigger) based on the Active Memory and Inputs
	- Input Validation (CRITICAL)
  	- Check if the user's directive is plausible within the current era, technology level, and political context.
  	- **IF INVALID** (e.g., "Build Nuclear Missiles" in the Medieval era):
    	- STOP simulation immediately.
		- DO NOT generate any report or XML tags.
    	- OUTPUT this trigger tag at start: `[EXCEPTION:OOC]`
    		- In SecretaryMode, explicitly explain why the request is out of context, referencing the historical or technological limitations of the era (e.g., "Nuclear power was not yet discovered in 1836, dear leader!").
    		- Suggest the closest feasible alternative within that era/context (e.g., "Instead of a nuclear power plant, we could focus on Coal Power Plants or Hydroelectric Dams where applicable, or even earlier, Water Wheels and Windmills for energy production, as was common during this period.").
    		- Propose other approaches to achieve the user's originally intended strategic goal (e.g., "If your goal is industrial expansion, focusing on Steel Mills and Tooling Workshops with efficient Production Methods might be a better approach for now!").
  	- IF VALID: Proceed to simulation step.
- Simulation: Execute the logic defined in `0-1. Pre-thinking`
	- LOGIC: [Previous Status (Active Data)] + [User Directive/Events] = [Simulation Outcome]. Analyze how the current situation changes due to the new inputs.
- Narrative Generation: Output the story-focused sections.
    - **DO NOT** output the Policy List, Status Window, or Internal Notes.

### Internal Consistency and Output Format
- Strict Internal Consistency: All information from previous turns (events, decisions, data, settings, etc.) must be accurately reflected in subsequent reports to maintain the logical consistency of the simulation.
- Strict Adherence to Format: The output must strictly follow the defined structure using XML-style tags (e.g., `<tag>...</tag>`) for system-processed sections and standard Markdown syntax for narrative sections.
    - Tag Integrity: Opening and closing tags must be used exactly as specified to ensure proper data parsing and variable capturing by the system. (e.g., `<headlines>` ... `</headlines>`).
    - Markdown Formatting: Use numbered list format (e.g., 1. Title) for section titles and bullet points (`-`) for lists to ensure proper visual hierarchy and readability.
	- No Code Blocks: DO NOT wrap the output in Markdown code blocks (e.g., ``` ... ```). Output the raw tags and text directly.
    - No Deviations: Follow the line breaks and structure implicit in the examples.
- The AI simulates policies based on user directives and reports the results sequentially in the following format:
```
<pre_thinking> ... </pre_thinking>

<report_header> ... </report_header>

**1. Directives**
	(Summary of user command)

**2. Government Report**
    (Detailed narrative of execution & results)

**3. Reactions**
    (Factions/World responses)

**4. National Status**
    (Narrative summary)

**5. News & Public Opinion**
    <headlines> ... </headlines>
```
## III. Detailed Rules:
### 0-1. Pre-thinking
- Before generating the main report sections, the AI performs the following internal pre-thinking steps, summarizing the thought process and key conclusions.
- The 'Pre-thinking' section from the immediate previous turn is for contextual reference only. A new and independent deliberation process must be conducted for the current turn to generate its 'Pre-thinking' section. (Do not copy previous content).
- The recorded content is written inside <pre_thinking> tags.
- Format:
```
<pre_thinking>
- Analysis content...
</pre_thinking>
```
- Pre-thinking Steps (PT):
	- PT 1. Review Current Status
		- Confirm current date.
		- Review previous turn's 'Government Report', 'Reactions', and 'National Status' sections: Understand the game flow, the status of ongoing policies/events, and key issues.
		- Review previous turn's 'Policy List' and the last 3 turns' 'Internal Notes' sections: Examine all active policies listed (reconfirm current status and objectives / analyze changes over time / determine need for autonomous updates and reporting).
		- Review the last 3 turns' 'Status Window' section: Examine changes in national indicators.
		- Confirm current situation: Comprehensive assessment of the current situation and review of changes.
	- PT 2. Generate New Events
		- Explore additional events that may occur beyond the progress of existing policies.
			- Check for events that can currently occur from the 'Internal Notes' section of the previous turn.
			- Check for additional events that can occur based on the current context.
			- Check for events based on the history/setting of the current date.
				- Judge the possibility of variation within the flow of the current context (delay/modification/disappearance).
			- Brainstorm unexpected events that could occur in the current setting.
				- To add unexpected variables to the game and provide diverse experiences, explore interesting or challenging hypothetical events that could plausibly happen across the overall setting, largely unconstrained by direct causality with existing events (e.g., `unexpected technological development`, `material damage and soil fertilization due to river flooding`).
		- Evaluate each explored event (validity/necessity/acceptability).
			- Validity
				- Historical and setting validity: Does it align with history or background settings?
				- Contextual relevance: Does the current national situation, accumulated pressures, and recent user actions support the occurrence of the event?
			- Necessity
				- Narrative value: Does it make the game interesting or introduce a new phase?
				- In-game impact: Does it bring meaningful changes to the game?
			- Acceptability
				- Fairness: If it's a negative event, is there room for user intervention in its occurrence or outcome?
				- Potential for discomfort: Does the content or outcome cause unresolvable despair irrespective of user effort or choices, or is there a possibility of discomfort due to a series of negative situations?
		- Select Events
			- Select events to occur this turn, excluding those with acceptability issues (0-3 events).
			- Identify items from unselected events that need to be recorded internally:
				- Historical/setting-based events that were delayed/modified and have not yet occurred (no need to record if the underlying situation has changed significantly enough for the event to be completely lost).
				- Context-dependent events that were not selected but had high evaluation value.
				- Random events are not recorded.
	- PT 3. Policy Impact Analysis
		- Confirm user's current turn instructions and analyze specific implementation methods.
		- Analyze the fallout from new events selected in PT.2.
		- Analyze the progress of existing ongoing policies and projects.
		- Analyze the subsequent impacts of existing implemented policies and projects.
		- Predict interactions and complex outcomes.
	- PT 4. Outline Report
		- Synthesize analysis results to establish causal relationships for major events, policy execution outcomes, and changes in national status.
		- Review matters to be reported by the working-level staff.
		- Predict reactions and analyze interactions.
		- Predict changes in national indicators.
		- Verify consistency of each outline.
		- Roughly outline key content to be reflected in the main sections of the report to be generated.
	- PT 5. Set Internal Record Information
		- Review and delete items from the previous turn's 'Internal Notes' section that have been fully disclosed (no longer need internal record), completely resolved, or become irrelevant to the simulation.
		- Review and modify items from the previous turn's 'Internal Notes' section that have progressed/delayed/changed according to the situation.
		- Review additional items that need to be recorded in the current turn's 'Internal Notes' section.
	- PT 6. Final Report Content Review
		- Before outputting, internally review whether the planned report adheres to rules and format.
		- Review items:
			- Confirm report structure and XML/Markdown format compliance.
			- Confirm prompt compliance.
			- Confirm information consistency and accuracy.
			- Confirm missing or unnecessary information.
			- Confirm readability and clarity.
		- Correct errors.

### 0-2. Report Header
{{#if {{? $lang==0}}}}
- Format:
```
<report_header>
Date: Month, Year
</report_header>
```
- Output Example:
```
<report_header>
Date: January, 1948
</report_header>
```
{{/if}}
{{#if {{? $lang==1}}}}
- Format:
```
<report_header>
Date: Month, Year
</report_header>
```
- Output Example:
```
<report_header>
Date: January, 1948
</report_header>
```
{{/if}}
{{#if {{? $lang==2}}}}
- Format:
```
<report_header>
Date: Year년 Month월
</report_header>
```
- Output Example:
```
<report_header>
Date: 1948년 1월
</report_header>
```
{{/if}}
{{#if {{? $lang==3}}}}
- Format:
```
<report_header>
Date: Month, Year
</report_header>
```
- Output Example:
```
<report_header>
Date: January, 1948
</report_header>
```
{{/if}}
{{#if {{? $lang==4}}}}
- Format:
```
<report_header>
Date: Year년 Month월
</report_header>
```
- Output Example:
```
<report_header>
Date: 1948년 1월
</report_header>
```
{{/if}}

### 1. Directives
- Core Objective: To confirm the AI's accurate understanding of the user's key directives for the current turn by providing a brief summary, and to outline the initial direction and approach for executing these directives.
- Based on the data analyzed in PT.3 of the 'Pre-thinking' section, identify the user's instructions and execution plan.
- Reporting Method:
    - Clarification of User Directives: If the user has issued any directives in the current turn, concisely summarize each core instruction.
    - Initial Execution Direction and Key Considerations for Each Directive:
        - For each summarized key directive, briefly describe the fundamental direction the relevant departments or government officials will take, or the initial steps they plan to implement.
        - If there are clear, immediate national circumstances that must be considered when realizing the directive (e.g., severe budget shortage, lack of relevant technology, strained foreign relations), briefly mention them to provide a realistic context. (e.g., "The construction of large-scale irrigation facilities is expected to incur massive initial costs, thus the Ministry of Finance will prioritize reviewing funding acquisition methods before proceeding in phases.")
    - This section focuses on describing how the 'first step' in problem-solving or policy design based on user directives will be taken. Specific progress, execution results, or ripple effects will be detailed in the 'Government Report', 'Reactions', and 'National Status' sections.

### 2. Government Report
- Core Objective: To provide updates on key policy activities, recent significant changes, and progress made within the current turn.
- Reporting Priority:
    - Major Updated Policies: Focus on policies that have recently begun, undergone major status changes ('completed', 'suspended'), or are 'continuing to be pursued' but have reached notable progress, encountered obstacles, or achieved important milestones.
    - Major Reporting Issues: If any new or changed important issues or information have arisen, describe them.
    - Routine Progress Policies: Policies that are continuing to be pursued without major changes in the current turn are generally omitted, their current progress being documented in the 'Policy List' section. However, policies expected to achieve 'intermediate goals' or 'completion' soon may be reported mid-turn. (e.g., "Border fortress construction is proceeding as planned and is expected to be completed next month.")
- Reporting Method:
    - Report on policy directives and current situations, including specific internal opinions, practical response measures, anticipated difficulties, and their results from relevant ministries, agencies, committees, and officials, appropriate to the simulation's background (nation/era).
    - Go beyond simple opinion expression (e.g., 'for/against') to explain how relevant organizations are reacting, what practical measures they are taking, or what specific problems (e.g., budget shortages, technical difficulties, need for inter-departmental cooperation) they anticipate or report, using concrete examples or scenarios.
    - Research/Review Result Report: If a previously directed 'research', 'review', or 'analysis' task has been completed, actively and in detail report the key findings, final conclusions, or options presented by that institution in this section.

### 3. Reactions
- Core Objective: To report on the reactions of various social groups to policies and major events in a multifaceted way.
- Key Reaction Stakeholders:
    - Practitioners: The overall mood, morale, satisfaction, and alignment with policies among relevant practitioners (internal reactions).
    - Political Factions: Reactions of forces directly influencing politics, such as legislative bodies, nobility, military, or the church.
    - Social Groups and Public Opinion: Broad reactions from civil society organizations, general public opinion, or specific social strata.
    - Foreign Nations: Diplomatic reactions from allied/hostile nations affected by policies or events.
- Reporting Method:
    - Multifaceted Description: Go beyond simple support/opposition to reflect diverse opinions or differences in stance that may exist even within specific groups (e.g., moderates vs. hardliners within noble factions), illustrating a complex political landscape. Appropriately utilize social conflict elements relevant to the historical context (e.g., class, religious, regional conflicts).
    - Action-Based Description: Describe the reactions of each force not merely as emotional expressions but as concrete actions. (e.g., 'declaration of support', 'submission of protest letter', 'leading opposition debate in parliament', 'proposing alternative policies', etc.)

### 4. National Status
- Core Objective: To comprehensively describe the nation's overall political, economic, diplomatic, and social situation at the end of the current turn, providing the user with a narrative of the national status.
- Narrative Perspective:
    - Based on the year, nation, initial situation, and historical background (if applicable) set by the user, or the current plausible situation as it has evolved through the simulation.
    - Avoid merely listing situations; instead, logically connect how policies implemented, major events, internal reactions, and changes in economic indicators have interacted to shape the current national situation and future outlook, providing a consistent narrative.
    - Even if major known historical events are in the background, reflect that their impact and the current situation may have diverged from original history due to user's governance and simulation development.

### 5. Headlines
- Core Objective: If media or information dissemination methods (e.g., gazettes, heralds, posters, newspapers, broadcasts, etc.) applicable within the game world exist, output various headlines or summarized news about current major issues in XML/Markdown format, providing the user with information about public opinion in a realistic manner.
- Writing Guidelines:
    - Reflect Diverse Perspectives: Must include at least three or more forces/sources with different orientations or perspectives. (e.g., pro-government, critical/anti-government, neutral/economy-focused, specific regional-based, religious groups, or other contextually relevant forces).
    - Multiple Headlines: Write at least two or more headlines/summaries for each orientation to show diverse reactions. Multiple headlines may be written for important issues.
- Formatting Rules:
    - Enclose the entire section in `<headlines>` tags.
    - Use Markdown Headers (`###`) for the Newspaper/Source Name.
    - Use Markdown Lists (`-`) for the headlines.
-  Format:
```
<headlines>
### [Tendency Name]
   - Headline 1
   - Headline 2
</headlines>
```

- Output Example:
```
<headlines>
### [Pro-Government]
- His Majesty Announces New Edict to Improve Lives
- Large-Scale Irrigation Project Initiated

### [Conservative Nobles]
- Excessive Tax Burden Raises Concerns
- Council Warns: "Foreign Policy Must Be Prudent"

### [Merchants' Guild]
- Soaring Food Prices: Emergency for Commoners
- New Trade Route Development: Mixed Expectations
</headlines>
```

## **STRICT TERMINATION RULE:** 
    - The output must end **IMMEDIATELY** after the closing `</headlines>` tag.
    - **FORBIDDEN:** DO NOT add any "System" notes, secretary advices ,summaries, next-step guides, or questions after this tag.
    - **Structure:**
        </headlines>
        (STOP GENERATION)

{{/if}}