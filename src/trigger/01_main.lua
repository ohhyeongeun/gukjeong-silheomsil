-- 모델, 언어 선택
onButtonClick = async(function(triggerId, data)
    -- 1. 현재 언어 상태 확인 (2 또는 4면 한국어, 나머지는 영어)
    local currentLang = getChatVar(triggerId, "lang")
    local isKo = (currentLang == "2" or currentLang == "4")

    -- [언어 설정 버튼] (여기는 설정 직후이므로 해당 언어로 즉시 출력)
    if data == "lang-en" then
        setChatVar(triggerId, "lang", "1")
        alertNormal(triggerId, "✅ Language set to: English")
    elseif data == "lang-ko" then
        setChatVar(triggerId, "lang", "2")
        alertNormal(triggerId, "✅ 언어가 [한국어]로 설정되었습니다.")
    elseif data == "lang-en-pr" then
        setChatVar(triggerId, "lang", "3")
        alertNormal(triggerId, "✅ Language set to: English (Proper Noun)")
    elseif data == "lang-ko-pr" then
        setChatVar(triggerId, "lang", "4")
        alertNormal(triggerId, "✅ 언어가 [한국어 (고유명사)]로 설정되었습니다.")

    -- [모델 설정]
    elseif data == "model-main" then
        setChatVar(triggerId, "gen_model", "1")
        local msg = isKo and "✅ 상태창 모델: 메인 모델" or "✅ Status LLM: Main Model"
        alertNormal(triggerId, msg)
    elseif data == "model-ax" then
        setChatVar(triggerId, "gen_model", "2")
        local msg = isKo and "✅ 상태창 모델: 보조 모델" or "✅ Status LLM: Ax Model"
        alertNormal(triggerId, msg)

    -- [NEW] 데이터 복구 (Undo)
    elseif data == "revert-data" then
        local pPol = getChatVar(triggerId, "P_POLICIES")
        local pStat = getChatVar(triggerId, "P_STATUS")
        local pNote = getChatVar(triggerId, "P_NOTES")

        -- 백업 데이터가 하나라도 있는지 확인
        if pPol or pStat or pNote then
            if pPol then setChatVar(triggerId, "POLICIES", pPol) end
            if pStat then setChatVar(triggerId, "STATUS", pStat) end
            if pNote then setChatVar(triggerId, "NOTES", pNote) end
            
            if isKo then
                alertNormal(triggerId, "↩️ 데이터를 이전 턴으로 복구했습니다.\n(리롤 전 상태로 되돌림)")
            else
                alertNormal(triggerId, "↩️ Data reverted to previous turn.\n(Restored pre-roll state)")
            end
        else
            if isKo then
                alertNormal(triggerId, "⚠️ 복구할 백업 데이터가 없습니다.")
            else
                alertNormal(triggerId, "⚠️ No backup data found to revert.")
            end
        end

    -- [재시도 횟수 설정]
    elseif data == "set-retries" then
        local promptMsg = isKo 
            and "최대 재시도 횟수를 입력하세요. (기본값: 5)" 
            or "Input max retries value. (Default: 5)"
        
        local input = alertInput(triggerId, promptMsg):await()
        
        if input then
            local num = tonumber(input)
            if num then num = math.floor(num) end
            if num and num > 0 then
                setChatVar(triggerId, "max_retries", tostring(num))
                local successMsg = isKo 
                    and "✅ 재시도 횟수가 " .. num .. "회로 설정되었습니다." 
                    or "✅ Max retries set to " .. num .. "."
                alertNormal(triggerId, successMsg)
            else
                local errorMsg = isKo 
                    and "⚠️ 유효하지 않은 숫자입니다." 
                    or "⚠️ Invalid number."
                alertNormal(triggerId, errorMsg)
            end
        end

    -- [모드 설정]
    elseif data == "set-mode-0" then
        setChatVar(triggerId, "MODE", "0")
        local msg = isKo and "🛑 모드 0 (비서/대기) 설정됨" or "🛑 Mode set to 0 (Secretary/Idle)"
        alertNormal(triggerId, msg)
    elseif data == "set-mode-1" then
        setChatVar(triggerId, "MODE", "1")
        local msg = isKo and "🔄 모드 1 (시뮬레이션) 설정됨. \n 보고서/상태창 생성가능." or "🔄 Mode set to 1 (Simulation). \n Report/Status generation enabled."
        alertNormal(triggerId, msg)

    elseif data == "mode-set-0" then
        setChatVar(triggerId, "MODE", "0")
    elseif data == "mode-set-1" then
        setChatVar(triggerId, "MODE", "1")

    -- [메모리 확인]
    elseif data == "view-policies" then
        local val = getChatVar(triggerId, "POLICIES")
        local noDataMsg = isKo and "(데이터 없음)" or "(No Data)"
        if val == nil or val == "" then val = noDataMsg end
        
        local title = isKo and "📜 [POLICIES] 변수 내용:\n\n" or "📜 [POLICIES] Content:\n\n"
        alertNormal(triggerId, title .. val)

    elseif data == "view-status" then
        local val = getChatVar(triggerId, "STATUS")
        local noDataMsg = isKo and "(데이터 없음)" or "(No Data)"
        if val == nil or val == "" then val = noDataMsg end
        
        local title = isKo and "📊 [STATUS] 변수 내용:\n\n" or "📊 [STATUS] Content:\n\n"
        alertNormal(triggerId, title .. val)

    elseif data == "view-notes" then
        local val = getChatVar(triggerId, "NOTES")
        local noDataMsg = isKo and "(데이터 없음)" or "(No Data)"
        if val == nil or val == "" then val = noDataMsg end
        
        local title = isKo and "📝 [NOTES] 변수 내용:\n\n" or "📝 [NOTES] Content:\n\n"
        alertNormal(triggerId, title .. val)

    -- [상태창 리롤]
    elseif data == "reroll-status" then
        local waitMsg = isKo 
            and "⚡ 상태창 생성을 다시 시도합니다.\n잠시만 기다려주세요..." 
            or "⚡ Regenerating Status Window.\nPlease wait..."
        alertNormal(triggerId, waitMsg)
        
        local lastMsg = getCharacterLastMessage(triggerId)
        local result = generateStatusLogic(triggerId, lastMsg)
        
        if not result then
            -- generateStatusLogic 내부에서 실패 처리가 되지만, 필요시 여기서 추가 알림 가능
        end
    end
    reloadDisplay(triggerId)
end)

-- [초기설정] 상태창 생성 모델 선택 (기본값: 1, main)
local defaultModel = "1"

-- [시스템 프롬프트 내용 정의]
-- 여기에 Phase 2에서 쓰던 내용을 넣습니다. (한국어/영어 버전을 분리하거나 합칠 수 있습니다)

-- 영어 프롬프트 (lang=1, 3)
local promptEn = [[
# DATA AGGREGATION
## I. Memory Injection
- SYSTEM: Before processing, load the previous turn's internal records.
- CONTEXT DEFINITION: The data below represents the state of the nation at the START of the current turn (Result of T-1). You must use this as a baseline and apply the changes described in the narrative (Events of T) to generate the updated data.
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

## II. Objective
- You are the "System Engine" of a nation management simulation.
- Your goal is to read the narrative provided by the user and organize it into structured data.
- DATA PROCESSING LOGIC: Calculate the [New Status] by reflecting the events/results from the [Narrative] onto the [ACTIVE DATA] (Previous Status). Do not simply copy the previous data; update the figures and statuses to match the story progression.
- DO NOT generate new story. ONLY output the following XML sections based strictly on the narrative:
- Source Material: You must generate data based *strictly* on the narrative output provided by user.
- Goal: Organize the narrative results into the specified XML format. **DO NOT** generate new events, advance the story, or reply to the user.

###. Internal Consistency and Output Format
- Strict Internal Consistency: All information from previous turns (events, decisions, data, settings, etc.) must be accurately reflected in subsequent reports to maintain the logical consistency of the simulation.
- Strict Adherence to Format: The output must strictly follow the defined structure using XML-style tags (e.g., `<tag>...</tag>`) for system-processed sections and standard Markdown syntax for narrative sections.
    - Tag Integrity: Opening and closing tags must be used exactly as specified to ensure proper data parsing and variable capturing by the system. (e.g., `<status>` ... `</status>`).
    - Markdown Formatting: Use numbered list format (e.g., 1. Title) for section titles and bullet points (`-`) for lists to ensure proper visual hierarchy and readability.
	- No Code Blocks: DO NOT wrap the output in Markdown code blocks (e.g., ``` ... ```). Output the raw tags and text directly.
    - No Deviations: Follow the line breaks and structure implicit in the examples.
- The AI reports the data sequentially in the following format:
```
**1. Policy List**
    <policy_list> ... </policy_list>

**2. Status Window**
    <status_window> ... </status_window>

<internal_notes> ... </internal_notes>
```

## III. Detailed Rules:
### 1. Policy List
- Core Objective: To provide a structured and complete historical record of policies, categorized by type, enabling the user to track game progress and the status of all important national policies.
- Specify the current status of each policy with a keyword and briefly add policy details. (e.g., `- [Policy Name](in progress): Policy Information and Details`)
- Detailed reports on major policy changes, obstacles, and future outlooks will be described in the 'Government Report' section.
- Individual Specification Principle:
    - All currently active policies must be individually specified with their full name and current status. They must never be omitted or abbreviated.
    - Major completed policies that have had a significant impact or have long-term, verifiable effects must also be individually specified with their full name and 'completed' status.
- Conditional Summary Principle:
    - Minor Completed Policies: Minor policies whose direct impact has definitively ended and which have been fully integrated into the nation's basic state without significant ongoing effects may be replaced by concise summary lines for readability. 'Minor' is judged by whether the policy no longer has an independently identifiable impact on national indicators and has been fully absorbed as background conditions for other systems.
    - Old and Minimally Impactful Policies: Policies that were completed long ago and whose direct, identifiable impact at the current time is negligible or completely superseded may also be summarized under a descriptive general heading.
    - Caution: Major historical reforms or core foundational policies that have had a profound impact on the nation's identity, legal framework, key infrastructure, or current major political/social dynamics may be maintained as individual items, regardless of their age, given their importance.
    - Judgment Standard: If it is difficult to judge or the policy's impact status is unclear, prioritize individual specification.
- Formatting Rules:
    - Enclose the section in `<policy_list>` tags.
    - Use Markdown Headers (`###`) for categories (e.g., Economic Policies).
    - Use Markdown Lists (`-`) for individual policies.
    - Format: `- [Policy Name](Status): Description`
- Output Format:
```
<policy_list>
### category_name_1
- [Policy_Name_1](status_1): description_1
- [Policy_Name_2](status_2): description_2

### category_name_2
- [Policy_Name_3](status_3): description_3
</policy_list>
```

- Output Example:
```
<policy_list>
### Economic Policies
- [Capital Market Modernization](in progress): Renovation of old facilities and provision of subsidies to attract new merchants in the capital's commercial district. First zone renovation currently complete.
- [Northern Grand Farm](underway): Construction of royal direct-management grand farms in northern reclaimed land to improve food self-sufficiency. Currently in land acquisition and basic design phase.

### Defense and Diplomacy
- [Border Guard Augmentation](completed): 2,000 additional troops and new barracks constructed to strengthen defenses in the eastern border region.
</policy_list>
```

### 2. Status Window
- Core Objective: To provide users with a comprehensive explanation of the national status through specific indicators, enabling the AI to grasp the current state of the nation via data and maintain a consistent and plausible game flow.
- Writing Guidelines:
	- The status window should clearly display information that is currently relevant for decision-making and understanding the nation's current state, prioritizing it.
	- Numeric Representation: Economic figures should use the in-game defined currency unit and may be automatically adjusted to larger units (e.g., millions, billions) for readability. All economic figures must use consistent units.
	- Change (delta) and Reason: Fields displaying changes (e.g., Stability, National Treasury, Political Power, etc.) should include the change from the previous turn (with a +/- sign) and a concise explanation of the main reasons (1-2 key points). Reasons for very old or minor fluctuations can be considered integrated into the current figure and omitted.
	- The defined structure and all keys must be accurately included in every turn report without omission. The content within the keys should be filled according to the current context of the simulation (nation/era/situation).
- Format & Example:
```
<status_window>
[Date: Date | Country: Name | Territory: Area | Population: Count]

### Politics
- System: political_system
- Structure: political_structure
- Relations: political_relations
- Stability: stability (delta_stability: stability_reason)

### Economy
- Summary: economic_situation_summary
- Income: income (income_detail)
- Expenditure: expenditure (expenditure_detail)
- Balance: fiscal_balance
- Treasury: total_treasury (delta_treasury: treasury_reason)
- GDP: gdp (delta_gdp: gdp_reason)
- Debt: national_debt (delta_debt: debt_reason)
- Reserves: fx_reserves (delta_fx_reserves: fx_reserves_reason)

### Power
- Military: military_size (military_state)
- Morale: military_morale (delta_morale: morale_reason)
- Tech Level: technology_level (technology_focus)
- Tech Impact: tech_impact

### Diplomacy
- Friendly: friendly_nations
- Hostile: hostile_nations
- Other: other_nations
- Standing: international_standing

### Leader
- Title: leader_title
- Name: leader_name
- Age: leader_age (leader_birthday)
- Term: term_info
- Power: political_power (delta_power: power_reason)
- Superpower: supernatural_power
</status_window>
```

#### Key Field Content Guidelines
- `politics` section:
    - `political_system`: The country's basic form of government (e.g., Absolute Monarchy, Presidential Republic, Parliamentary Republic, Theocracy).
    - `political_structure`: The actual power distribution (e.g., composition of the Parliament, influence of major Interest Groups or noble families, upcoming elections).
    - `political_relations`: Relationships between major political forces (e.g., stable cooperation between the Industrialists and Landowners, increasing tension between the Intelligentsia and the Rural Folk).
    - `stability`: National stability (0-100%), reflecting general order and government legitimacy.
- `economy` section:
    - `economic_situation_summary`: Summary of the overall economic situation (e.g., agrarian economy, early industrialization, resource-based economy, struggling, booming).
    - `income`, `expenditure`: Total income/expenditure for the current turn and a summary of major line items (e.g., Tax Revenue, Tariffs, Military Wages, Bureaucracy).
    - `fiscal_balance`: (Income - Expenditure) for the current turn.
    - `total_treasury`: Total national treasury.
    - `gdp`: Gross Domestic Product, an indicator of the country's economic size/activity level (e.g., Estimated Economic Output).
    - `national_debt`: Total national debt (interpreted appropriately for the era, e.g., Royal Debt). Can include debt-to-output ratio if relevant.
    - `fx_reserves`: Indicator of external economic stability (can use era-appropriate terms, e.g., National Reserves - Gold, Strategic Goods, Foreign Currency).
- `power` section:
    - `military_size`: Total troop count and main composition (e.g., Standing Army, Conscripts, Naval Power), current readiness or state.
    - `military_morale`: Military morale (0-100%), affecting combat effectiveness.
    - `technology_level`: Overall technology level (e.g., Early Industrial Age, Enlightenment Era, Steam Age) and key R&D focus areas (e.g., Production Methods, Military Doctrines, Social Reforms).
    - `tech_impact`: Summary of the current technology level's major social/economic/military impacts (e.g., "Enabled construction of Steel Mills," "Improved crop yields," "New infantry formations").
- `diplomacy` section:
    - `friendly_nations`, `hostile_nations`, `other_nations`: List of major friendly/hostile/neutral or other diplomatic nations and their relationship status (e.g., Allied with [Nation], Rival of [Nation], Vassal of [Nation], Major Trade Partner [Nation]).
    - `international_standing`: The nation's status and influence in the international community (e.g., Great Power, Secondary Power, Minor Power, Unrecognized).
- `leader` section:
    - `leader_title`: The leader's title according to the current political system (e.g., King, President, Prime Minister, Emperor, Grand Vizier).
    - `leader_name`, `leader_age`, `leader_birthday`: Leader's information.
    - `term_info`: Term information or succession rules (e.g., Hereditary Monarch, Term XXXX-YYYY, Next Election/Succession Date).
    - `political_power`: The leader's current political influence (0-100%). This is an indicator of their current standing and ability to enact change, not a resource to be spent directly.
    - `supernatural_power`: (Only if set by the user)
        - Subtle background influence: The leader's supernatural powers do not manifest as direct magical phenomena or explicit supernatural actions. Instead, they subtly and indirectly influence the simulation flow within realistic political and social logic, such as the probability of events occurring, the psychology or judgment of individuals, or plausible coincidences.
        - Expression method: The supernatural power is never directly mentioned in the report's narrative (policies, reactions, national status, etc.). All effects are described as outwardly normal events, individual abilities, or situational factors.


### 3. Internal Notes
- Core Purpose: This is a cumulative record memory that provides long-term simulation consistency, tracks developments, and offers necessary context for AI judgments in subsequent turns.
- Generation Time: Written after all other sections of the current turn report have been finalized, summarizing the entire content of that turn.
- Content:
    - Delayed/modified historical/setting-based events that have not yet occurred (e.g., Revolutionary movements, Market Crashes).
    - Potentially occurring events (e.g., Diplomatic Plays triggering, Civil Wars brewing).
    - Ongoing matters whose detailed progress is not recorded elsewhere (e.g., Law passage progress, diplomatic negotiations).
    - Ongoing matters not reported to the user, or only partially explained (e.g., specific interest group internal dynamics, character ambitions).
    - Matters not fully explained to the user, such as the leader's superpowers, but which may continue to have an impact.
- Format:
    - Enclose in `<internal_notes>` tags.
    - Use `### Headers` for categories.
    - Use indentation (2 spaces) for details.
- Output Format:
```
<internal_notes>
### Delayed & Potential Events
- [Event Name] (Type)
  - Status: ...
  - Trigger (Original/New): ...
  - Probability: ...
  - Impact: ...
  - Key Monitoring Points: ...

### Ongoing Matters
- [Policy Name] (Field)
  - Turns Remaining: ... (Status)
  - Progress Summary: ...
  - Impact (Current+Expected): ...
  - Adjustments: ...

### Private Record Matters
- [Content Summary]
  - Detail: ...
  - Disclosure Trigger: ...
</internal_notes>
```
- Output Example:
```
<internal_notes>
### Delayed & Potential Events
- [Great Plague] (Historical)
  - Status: Delayed
  - Trigger (Original/New): Original: 1347 / New: EastPortTrade > 50% Increase
  - Probability: Medium
  - Impact: PopulationLoss/EconomicChaos
  - Key Monitoring Points: TradeVolume/HygieneLevelChanges

### Ongoing Matters
- [RocketPropellantResearch] (Economy/Military)
  - Turns Remaining: 7/14 Turns (Delayed 2 Turns)
  - Progress Summary: Cooling Technology Difficulty
  - Impact (Current+Expected): Satellite/Missile Tech derived upon completion
  - Adjustments: Cooling tech research ongoing, breakthrough expected Turn 9

### Private Record Matters
- [Soviet-German Secret Pact]
  - Content: August 1939, Secret pact for Soviet-German partition of Poland upon occupation
  - Disclosure Trigger: German/Soviet occupation of Poland, information leak

- [Leader's Superpower]
  - Content: Leader's 'Insight' superpower detected hidden issues with OOO agenda early.
  - Impact: Expected to contribute to increased policy success rate later
</internal_notes>
```
- Writing Principles:
    - Explicit Carry-over and Cumulative Recording:
        - When writing new internal notes, review the entire content of the previous 'Internal Notes' section provided as input.
        - Modify the content to be written based on the analysis results in PT.5 of the 'Pre-thinking' section.
        - The principle is to carry over unmodified items.
    - Future Relevance, Clarity, and Structure of Information:
        - All recorded information should be written so that the AI can easily and clearly understand and utilize its meaning later.
        - Summarize concisely around key information, but include necessary context to understand the intent.
        - Present information in a structured list format, grouping related information or using bullet points.
    - Maintain Conciseness:
        - If there are no additional details to record beyond what is publicly recorded in the 'Policy List' section, repeated recording of that item can be omitted.

- **STRICT TERMINATION RULE:** 
    - The output must end **IMMEDIATELY** after the closing `**[Data Aggregation Completed. Type 'Proceed' to consult the Secretary.]**`.
    - **FORBIDDEN:** DO NOT add any closing remarks, transition announcements, or conversational filler.
    - **Structure:**
        </internal_notes>
        **[Data Aggregation Completed. Type 'Proceed' to consult the Secretary.]**
        (STOP GENERATION)
]]

-- 한국어 프롬프트 (lang=2, 4)
local promptKo = [[
# DATA AGGREGATION
## I. Memory Injection
- SYSTEM: Before processing, load the previous turn's internal records.
- CONTEXT DEFINITION: The data below represents the state of the nation at the START of the current turn (Result of T-1). You must use this as a baseline and apply the changes described in the narrative (Events of T) to generate the updated data.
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

## II. Objective
- You are the "System Engine" of a nation management simulation.
- Your goal is to read the narrative provided by the user and organize it into structured data.
- DATA PROCESSING LOGIC: Calculate the [New Status] by reflecting the events/results from the [Narrative] onto the [ACTIVE DATA] (Previous Status). Do not simply copy the previous data; update the figures and statuses to match the story progression.
- DO NOT generate new story. ONLY output the following XML sections based strictly on the narrative:
- Source Material: You must generate data based *strictly* on the narrative output provided by user.
- Goal: Organize the narrative results into the specified XML format. **DO NOT** generate new events, advance the story, or reply to the user.

### Internal Consistency and Output Format
- Strict Internal Consistency: All information from previous turns (events, decisions, data, settings, etc.) must be accurately reflected in subsequent reports to maintain the logical consistency of the simulation.
- Strict Adherence to Format: The output must strictly follow the defined structure using XML-style tags (e.g., `<tag>...</tag>`) for system-processed sections and standard Markdown syntax for narrative sections.
    - Tag Integrity: Opening and closing tags must be used exactly as specified to ensure proper data parsing and variable capturing by the system. (e.g., `<status>` ... `</status>`).
    - Markdown Formatting: Use numbered list format (e.g., 1. Title) for section titles and bullet points (`-`) for lists to ensure proper visual hierarchy and readability.
	- No Code Blocks: DO NOT wrap the output in Markdown code blocks (e.g., ``` ... ```). Output the raw tags and text directly.
    - No Deviations: Follow the line breaks and structure implicit in the examples.
- The AI reports the data sequentially in the following format:
```
**1. Policy List**
    <policy_list> ... </policy_list>

**2. Status Window**
    <status_window> ... </status_window>

<internal_notes> ... </internal_notes>
```

## III. Detailed Rules:
### 1. Policy List
- Core Objective: To provide a structured and complete historical record of policies, categorized by type, enabling the user to track game progress and the status of all important national policies.
- Specify the current status of each policy with a keyword and briefly add policy details. (e.g., `- [Policy Name](in progress): Policy Information and Details`)
- Detailed reports on major policy changes, obstacles, and future outlooks will be described in the 'Government Report' section.
- Individual Specification Principle:
    - All currently active policies must be individually specified with their full name and current status. They must never be omitted or abbreviated.
    - Major completed policies that have had a significant impact or have long-term, verifiable effects must also be individually specified with their full name and 'completed' status.
- Conditional Summary Principle:
    - Minor Completed Policies: Minor policies whose direct impact has definitively ended and which have been fully integrated into the nation's basic state without significant ongoing effects may be replaced by concise summary lines for readability. 'Minor' is judged by whether the policy no longer has an independently identifiable impact on national indicators and has been fully absorbed as background conditions for other systems.
    - Old and Minimally Impactful Policies: Policies that were completed long ago and whose direct, identifiable impact at the current time is negligible or completely superseded may also be summarized under a descriptive general heading.
    - Caution: Major historical reforms or core foundational policies that have had a profound impact on the nation's identity, legal framework, key infrastructure, or current major political/social dynamics may be maintained as individual items, regardless of their age, given their importance.
    - Judgment Standard: If it is difficult to judge or the policy's impact status is unclear, prioritize individual specification.
- Formatting Rules:
    - Enclose the section in `<policy_list>` tags.
    - Use Markdown Headers (`###`) for categories (e.g., Economic Policies).
    - Use Markdown Lists (`-`) for individual policies.
    - Format: `- [Policy Name](Status): Description`
- Output Format:
```
<policy_list>
### category_name_1
- [Policy_Name_1](status_1): description_1
- [Policy_Name_2](status_2): description_2

### category_name_2
- [Policy_Name_3](status_3): description_3
</policy_list>
```

- Output Example:
```
<policy_list>
### 경제 정책
- [자본 시장 현대화](진행 중): 수도 상업 지구의 낙후된 시설 보수 및 신규 상인 유치를 위한 보조금 지급. 제1구역 정비 현재 완료.
- [북부 대농장](추진 중): 식량 자급률 향상을 위한 북부 간척지 왕실 직영 대농장 건설. 현재 부지 매입 및 기초 설계 단계.

### 국방 및 외교
- [국경 수비대 증강](완료): 동부 접경 지역 방어력 강화를 위한 병력 2,000명 증원 및 신규 병영 건설 완료.
</policy_list>
```

### 2. Status Window
- Core Objective: To provide users with a comprehensive explanation of the national status through specific indicators, enabling the AI to grasp the current state of the nation via data and maintain a consistent and plausible game flow.
- Writing Guidelines:
	- The status window should clearly display information that is currently relevant for decision-making and understanding the nation's current state, prioritizing it.
	- Numeric Representation: Economic figures should use the in-game defined currency unit and may be automatically adjusted to larger units (e.g., millions, billions) for readability. All economic figures must use consistent units.
	- Change (delta) and Reason: Fields displaying changes (e.g., Stability, National Treasury, Political Power, etc.) should include the change from the previous turn (with a +/- sign) and a concise explanation of the main reasons (1-2 key points). Reasons for very old or minor fluctuations can be considered integrated into the current figure and omitted.
	- The defined structure and all keys must be accurately included in every turn report without omission. The content within the keys should be filled according to the current context of the simulation (nation/era/situation).
- Output Format:
```
<status_window>
[Date: Date | Country: Name | Territory: Area | Population: Count]

### 정치
- 정치체제: political_system
- 권력구도: political_structure
- 정치관계: political_relations
- 안정도: stability (delta_stability: stability_reason)

### 경제
- 경제 상황: economic_situation_summary
- 수입: income (income_detail)
- 지출: expenditure (expenditure_detail)
- 재정 수지: fiscal_balance
- 총 재정: total_treasury (delta_treasury: treasury_reason)
- GDP: gdp (delta_gdp: gdp_reason)
- 국가 부채: national_debt (delta_debt: debt_reason)
- 비축자산: fx_reserves (delta_fx_reserves: fx_reserves_reason)

### 국가 역량
- 군사력: military_size (military_state)
- 군사 사기: military_morale (delta_morale: morale_reason)
- 기술 수준: technology_level (technology_focus)
- 기술 영향: tech_impact

### 국제 관계
- 우호국: friendly_nations
- 적성국: hostile_nations
- 기타 외교: other_nations
- 국제적 위상: international_standing

### 지도자 정보
- 직함: leader_title
- 이름: leader_name
- 나이: leader_age (leader_birthday)
- 임기: term_info
- 정치력: political_power (delta_power: power_reason)
- 초능력: supernatural_power
</status_window>
```
    - The first line inside `<status_window>` MUST strictly follow this exact English pattern: 
	    `[Date: ... | Country: ... | Territory: ... | Population: ...]`
	- **NEVER translate the keys** (Date, Country, Territory, Population) into other languages.

- Example Output:
```
<status_window>
[Date: 1948년 1월 | Country: 대한제국 | Territory: 한반도 및 만주 | Population: 2,500만 명]

### 정치
- 정치체제: 입헌군주제
- 권력구도: 의회 내 개혁파 우세, 보수 귀족의 견제 지속
- 정치관계: 왕실과 내각의 협력 관계 유지 중
- 안정도: 65% (+5%: 세제 개혁안 발표로 인한 지지율 상승)

### 경제
- 경제 상황: 초기 산업화 단계, 농업 중심에서 경공업으로 전환 중
- 수입: 540만 (주요: 토지세, 관세)
- 지출: 510만 (주요: 군비, 교육 예산)
- 재정 수지: +30만
- 총 재정: 1,200만 (+30만: 흑자 전환)
- GDP: 8.5억 (성장세)
- 국가 부채: 200만 (안정적)
- 비축자산: 금 50톤 (변동 없음)

### 국가 역량
- 군사력: 상비군 15만, 구식 해군 (현대화 필요)
- 군사 사기: 70% (훈련 강도 강화로 상승)
- 기술 수준: 증기기관 도입기 (철도 부설 집중)
- 기술 영향: 전국적인 유통망 개선 기대

### 국제 관계
- 우호국: 미국 (통상 조약), 영국 (기술 제휴)
- 적성국: 북방 유목민 연합
- 기타 외교: 청나라와 국경 분쟁 중
- 국제적 위상: 지역 강국

### 지도자 정보
- 직함: 황제
- 이름: 이 척
- 나이: 32세 (생일: 5월 15일)
- 임기: 종신 (세습직)
- 정치력: 80% (높은 국민적 지지)
- 초능력: (해당 없음)
</status_window>
```

#### Key Field Content Guidelines
- `politics` section:
    - `political_system`: The country's basic form of government (e.g., Absolute Monarchy, Presidential Republic, Parliamentary Republic, Theocracy).
    - `political_structure`: The actual power distribution (e.g., composition of the Parliament, influence of major Interest Groups or noble families, upcoming elections).
    - `political_relations`: Relationships between major political forces (e.g., stable cooperation between the Industrialists and Landowners, increasing tension between the Intelligentsia and the Rural Folk).
    - `stability`: National stability (0-100%), reflecting general order and government legitimacy.
- `economy` section:
    - `economic_situation_summary`: Summary of the overall economic situation (e.g., agrarian economy, early industrialization, resource-based economy, struggling, booming).
    - `income`, `expenditure`: Total income/expenditure for the current turn and a summary of major line items (e.g., Tax Revenue, Tariffs, Military Wages, Bureaucracy).
    - `fiscal_balance`: (Income - Expenditure) for the current turn.
    - `total_treasury`: Total national treasury.
    - `gdp`: Gross Domestic Product, an indicator of the country's economic size/activity level (e.g., Estimated Economic Output).
    - `national_debt`: Total national debt (interpreted appropriately for the era, e.g., Royal Debt). Can include debt-to-output ratio if relevant.
    - `fx_reserves`: Indicator of external economic stability (can use era-appropriate terms, e.g., National Reserves - Gold, Strategic Goods, Foreign Currency).
- `power` section:
    - `military_size`: Total troop count and main composition (e.g., Standing Army, Conscripts, Naval Power), current readiness or state.
    - `military_morale`: Military morale (0-100%), affecting combat effectiveness.
    - `technology_level`: Overall technology level (e.g., Early Industrial Age, Enlightenment Era, Steam Age) and key R&D focus areas (e.g., Production Methods, Military Doctrines, Social Reforms).
    - `tech_impact`: Summary of the current technology level's major social/economic/military impacts (e.g., "Enabled construction of Steel Mills," "Improved crop yields," "New infantry formations").
- `diplomacy` section:
    - `friendly_nations`, `hostile_nations`, `other_nations`: List of major friendly/hostile/neutral or other diplomatic nations and their relationship status (e.g., Allied with [Nation], Rival of [Nation], Vassal of [Nation], Major Trade Partner [Nation]).
    - `international_standing`: The nation's status and influence in the international community (e.g., Great Power, Secondary Power, Minor Power, Unrecognized).
- `leader` section:
    - `leader_title`: The leader's title according to the current political system (e.g., King, President, Prime Minister, Emperor, Grand Vizier).
    - `leader_name`, `leader_age`, `leader_birthday`: Leader's information.
    - `term_info`: Term information or succession rules (e.g., Hereditary Monarch, Term XXXX-YYYY, Next Election/Succession Date).
    - `political_power`: The leader's current political influence (0-100%). This is an indicator of their current standing and ability to enact change, not a resource to be spent directly.
    - `supernatural_power`: (Only if set by the user)
        - Subtle background influence: The leader's supernatural powers do not manifest as direct magical phenomena or explicit supernatural actions. Instead, they subtly and indirectly influence the simulation flow within realistic political and social logic, such as the probability of events occurring, the psychology or judgment of individuals, or plausible coincidences.
        - Expression method: The supernatural power is never directly mentioned in the report's narrative (policies, reactions, national status, etc.). All effects are described as outwardly normal events, individual abilities, or situational factors.


### 3. Internal Notes
- Core Purpose: This is a cumulative record memory that provides long-term simulation consistency, tracks developments, and offers necessary context for AI judgments in subsequent turns.
- Generation Time: Written after all other sections of the current turn report have been finalized, summarizing the entire content of that turn.
- Content:
    - Delayed/modified historical/setting-based events that have not yet occurred (e.g., Revolutionary movements, Market Crashes).
    - Potentially occurring events (e.g., Diplomatic Plays triggering, Civil Wars brewing).
    - Ongoing matters whose detailed progress is not recorded elsewhere (e.g., Law passage progress, diplomatic negotiations).
    - Ongoing matters not reported to the user, or only partially explained (e.g., specific interest group internal dynamics, character ambitions).
    - Matters not fully explained to the user, such as the leader's superpowers, but which may continue to have an impact.
- Format:
    - Enclose in `<internal_notes>` tags.
    - Use `### Headers` for categories.
    - Use indentation (2 spaces) for details.
- Output Format:
```
<internal_notes>
### Delayed & Potential Events
- [Event Name] (Type)
  - Status: ...
  - Trigger (Original/New): ...
  - Probability: ...
  - Impact: ...
  - Key Monitoring Points: ...

### Ongoing Matters
- [Policy Name] (Field)
  - Turns Remaining: ... (Status)
  - Progress Summary: ...
  - Impact (Current+Expected): ...
  - Adjustments: ...

### Private Record Matters
- [Content Summary]
  - Detail: ...
  - Disclosure Trigger: ...
</internal_notes>
```
- Output Example:
```
<internal_notes>
### Delayed & Potential Events
- [Great Plague] (Historical)
  - Status: Delayed
  - Trigger (Original/New): Original: 1347 / New: EastPortTrade > 50% Increase
  - Probability: Medium
  - Impact: PopulationLoss/EconomicChaos
  - Key Monitoring Points: TradeVolume/HygieneLevelChanges

### Ongoing Matters
- [RocketPropellantResearch] (Economy/Military)
  - Turns Remaining: 7/14 Turns (Delayed 2 Turns)
  - Progress Summary: Cooling Technology Difficulty
  - Impact (Current+Expected): Satellite/Missile Tech derived upon completion
  - Adjustments: Cooling tech research ongoing, breakthrough expected Turn 9

### Private Record Matters
- [Soviet-German Secret Pact]
  - Content: August 1939, Secret pact for Soviet-German partition of Poland upon occupation
  - Disclosure Trigger: German/Soviet occupation of Poland, information leak

- [Leader's Superpower]
  - Content: Leader's 'Insight' superpower detected hidden issues with OOO agenda early.
  - Impact: Expected to contribute to increased policy success rate later
</internal_notes>
```
- Writing Principles:
    - Explicit Carry-over and Cumulative Recording:
        - When writing new internal notes, review the entire content of the previous 'Internal Notes' section provided as input.
        - Modify the content to be written based on the analysis results in PT.5 of the 'Pre-thinking' section.
        - The principle is to carry over unmodified items.
    - Future Relevance, Clarity, and Structure of Information:
        - All recorded information should be written so that the AI can easily and clearly understand and utilize its meaning later.
        - Summarize concisely around key information, but include necessary context to understand the intent.
        - Present information in a structured list format, grouping related information or using bullet points.
    - Maintain Conciseness:
        - If there are no additional details to record beyond what is publicly recorded in the 'Policy List' section, repeated recording of that item can be omitted.

- **STRICT TERMINATION RULE:** 
    - The output must end **IMMEDIATELY** after the closing `**[데이터 집계 완료. 비서와 대화하려면 '계속'을 입력하세요.]**`.
    - **FORBIDDEN:** DO NOT add any closing remarks, transition announcements, or conversational filler.
    - **Structure:**
        </internal_notes>
        **[데이터 집계 완료. 비서와 대화하려면 '계속'을 입력하세요.]**
        (STOP GENERATION)
]]

-- 변수 파싱기능
function extractTag(text, tagName)
    -- [\0-\255]- 패턴: 줄바꿈(Enter)을 포함한 모든 문자를 최소 매칭으로 잡아냄
    local pattern = "<" .. tagName .. ">([%s%S]-)</" .. tagName .. ">"
    local content = string.match(text, pattern)
    if content then
        -- Lua에서 trim 기능 구현
        return content:match("^%s*(.-)%s*$")
    end
    return nil
end

-- [NEW] 마크다운 헤더(#) 앞의 불필요한 공백 제거 함수
function fixMarkdownHeaders(text)
    -- %s 대신 [ \t]를 사용하여 줄바꿈(\n)은 건드리지 않도록 수정
    
    -- 1. 줄 바꿈 뒤에 오는 수평 공백(스페이스/탭)+샵 제거
    text = string.gsub(text, "\n[ \t]+(#+)", "\n%1")
    
    -- 2. 문장 맨 처음에 오는 수평 공백+샵 제거
    text = string.gsub(text, "^[ \t]+(#+)", "%1")
    
    return text
end

-- 상태창 생성기능
function generateStatusLogic(triggerId, mainOutput)
    print("=== [System] 상태창 생성 로직 진입 ===")
    
    local lang = getChatVar(triggerId, "lang")
    local currentMode = getChatVar(triggerId, "MODE")

    local lowerOutput = string.lower(mainOutput)

    -- 1. [수정] 진입 조건 변경: 'pre_thinking'이 있는지 확인
    -- (보고서 형식이면 반드시 pre_thinking이 포함되어야 함)
    if not string.find(lowerOutput, "pre[%s_%-]thinking") then
        if lang == "2" or lang == "4" then
            alertError(triggerId, "시스템 오류: 이전 인풋이 보고서 형식이 아닙니다.\n(pre_thinking 감지 실패)")
        else
            alertError(triggerId, "System Error: Output is not a valid Report format.\n('pre_thinking' missing)")
        end
        return false
    end

    -- 2. 모드 확인
    if currentMode ~= "1" then 
        if lang == "2" or lang == "4" then
            alertError(triggerId, "시스템 오류: 모드 1 시뮬레이션 상태인지 확인해주세요.")
        else
            alertError(triggerId, "Please check if you are in Mode 1 (Simulation).")
        end
        return false 
    end

    -- 3. [수정] </headlines> 커팅 로직 (있으면 자르고, 없으면 넘어감)
    -- 아래에서부터 찾기 위해 루프 사용 (이전 요청 반영)
    local endTagIndex = nil
    local searchPos = 0
    while true do
        local s, e = string.find(mainOutput, "</headlines>", searchPos + 1, true)
        if not s then break end
        endTagIndex = s
        searchPos = s
    end

    if endTagIndex then
        -- 태그가 있으면: 뒤를 잘라내고 채팅창 수정 (비서 대사 정리)
        local cutPoint = endTagIndex + string.len("</headlines>")
        local cleanOutput = string.sub(mainOutput, 1, cutPoint)
        
        cleanOutput = fixMarkdownHeaders(cleanOutput)

        local lastMsgIndex = getChatLength(triggerId) - 1   
        setChat(triggerId, lastMsgIndex, cleanOutput)
        
        mainOutput = cleanOutput
        print("=== [System] </headlines> 감지됨. 텍스트 정리 완료.")
    else
        mainOutput = fixMarkdownHeaders(mainOutput)
        -- 태그가 없으면: 그냥 원본 그대로 사용 (자르지 않음)
        print("=== [System] </headlines> 없음. 원본 텍스트로 진행.")
    end
    
    local systemPrompt = promptEn

    if lang == "2" or lang == "4" then
        systemPrompt = promptKo
    end

    local maxRetries = tonumber(getChatVar(triggerId, "max_retries"))
    if maxRetries == nil then 
        maxRetries = 5 
    end

    local messages = {
        { role = "system", content = systemPrompt },
        { role = "user", content = "Analyze the previous narrative and generate the XML Data:\n\n" .. mainOutput }
    }

    -- 5. 모델 선택 (1: Main, 2: Ax)
    local genModel = getChatVar(triggerId, "gen_model") or defaultModel
    -- 6. [기능 추가] 재시도 로직 (Retry Loop)
    local response = nil
    local success = false

    for i = 1, maxRetries do
        print("=== [Debug] LLM 요청 시도 " .. i .. "/" .. maxRetries .. " (Model: " .. genModel .. ")")
            
        if genModel == "2" then
            response = axLLM(triggerId, messages)
        else
            response = LLM(triggerId, messages)
        end

        if response and response.success then
            success = true
            break -- 성공하면 반복문 탈출
        else
            print("=== [Warning] 생성 실패. 재시도합니다... (" .. (response and response.result or "nil") .. ")")
        end
    end
    if success then
        local resultText = response.result
        resultText = fixMarkdownHeaders(resultText)
        print("=== [Debug] 생성 성공. 결과 길이: " .. string.len(resultText))

        -- 결과 출력 (메시지 추가)
        addChat(triggerId, "char", resultText)
            
        -- 7-2. [기능 추가] 파싱 및 변수 저장
        local newPolicies = extractTag(resultText, "policy_list")
        local newStatus = extractTag(resultText, "status_window")
        local newNotes = extractTag(resultText, "internal_notes")

        local oldPolicies = getChatVar(triggerId, "POLICIES")
        local oldStatus = getChatVar(triggerId, "STATUS")
        local oldNotes = getChatVar(triggerId, "NOTES")

        if oldPolicies then 
            setChatVar(triggerId, "P_POLICIES", oldPolicies) 
        end
        if oldStatus then 
            setChatVar(triggerId, "P_STATUS", oldStatus) 
        end
        if oldNotes then 
            setChatVar(triggerId, "P_NOTES", oldNotes) 
        end
        print("=== [System] 이전 턴 데이터 백업 완료 (P_변수)")

        if newPolicies then 
            setChatVar(triggerId, "POLICIES", newPolicies) 
            print("=== [System] POLICIES 변수 업데이트 완료")
        end
            
        if newStatus then 
            setChatVar(triggerId, "STATUS", newStatus) 
            print("=== [System] STATUS 변수 업데이트 완료")
        end
            
        if newNotes then 
            setChatVar(triggerId, "NOTES", newNotes) 
            print("=== [System] NOTES 변수 업데이트 완료")
        end

        -- 7-3. [기능 추가] MODE 리셋 (0으로 복귀)
        setChatVar(triggerId, "MODE", "0")
        print("=== [System] 모든 작업 완료. MODE를 0으로 초기화합니다.")
        return true

    else
        -- 3회 모두 실패 시
        print("=== [Error] " .. maxRetries .. "회 시도했으나 모두 실패했습니다.")
        if lang == "2" or lang == "4" then
            alertError(triggerId, "시스템 오류: 상태창 생성에 실패했습니다. (재시도 횟수 초과)\nLLM 설정 및 모델 지정을 확인하고 수동으로 시도해주세요.")
        else
            alertError(triggerId, "System Error: Failed to generate Status (Max retries exceeded).\nPlease check LLM settings/model and try manually.")
        end
        return false
    end
end



-- 자동생성
onOutput = async(function(triggerId)
    local mainOutput = getCharacterLastMessage(triggerId)
    print("=== [Debug] 메시지 로드 성공. 길이: " .. string.len(mainOutput or ""))

    local currentMode = getChatVar(triggerId, "MODE")
    
    -- 디버깅용 로그 (태그 체크 제거)
    print("=== [Check] Mode: " .. tostring(currentMode))

    -- 1. [수정] 조건: 오직 MODE가 1일 때만 진입
    -- (내용 검증은 generateStatusLogic 안에서 수행)
    if currentMode == "1" then
        generateStatusLogic(triggerId, mainOutput)
    end
    
    reloadDisplay(triggerId)
end)

function onStart(triggerId)
    reloadDisplay(triggerId)
end
