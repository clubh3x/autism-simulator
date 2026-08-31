class_name MondayData
extends RefCounted

static func route() -> Array[Dictionary]:
	return [
		{
			"time": "7:00 AM",
			"place": "HOME",
			"caption": "Morning routine went well.",
			"action": "BEGIN COMMUTE",
			"next_index": 1,
			"next_time": "8:05 AM",
			"deltas": {"stability": 5},
			"result": "The familiar morning routine helps. Stability +5.",
			"elapsed": "0h 00m elapsed",
		},
		{
			"time": "8:05 AM",
			"place": "COMMUTE",
			"caption": "Crowded bus.",
			"action": "RIDE TO THE OFFICE",
			"next_index": 2,
			"next_time": "8:30 AM",
			"deltas": {"energy": -2, "sensory": 6},
			"result": "The bus is crowded and loud. Energy -2. Sensory Load +6.",
			"elapsed": "1h 05m elapsed",
		},
		{
			"time": "8:30 AM",
			"place": "THE OFFICE",
			"caption": "Team standup ahead.",
			"action": "OPEN BREAK-ROOM ENCOUNTER",
			"encounter_id": "break_room",
			"elapsed": "1h 30m elapsed",
		},
		{
			"time": "12:00 PM",
			"place": "LUNCH",
			"caption": "New restaurant?",
			"action": "HANDLE THE LUNCH CHANGE",
			"encounter_id": "lunch_change",
			"elapsed": "5h 00m elapsed",
		},
		{
			"time": "5:30 PM",
			"place": "GROCERY STORE",
			"caption": "Bright lights, long aisles.",
			"action": "FINISH THE GROCERY RUN",
			"encounter_id": "grocery_lights",
			"elapsed": "10h 30m elapsed",
		},
		{
			"time": "6:15 PM",
			"place": "HOME",
			"caption": "End of day. Recover.",
			"action": "FINISH MONDAY",
			"finish": true,
			"elapsed": "11h 15m elapsed",
		},
	]

static func encounters() -> Array[Dictionary]:
	return [
		{
			"id": "break_room",
			"title": "Break-room conversation",
			"location": "OFFICE — BREAK ROOM",
			"character": "ALEX (COWORKER)",
			"intro": "Alex walks over with a coffee.",
			"dialogue": "Hey! Busy day, huh?\nSo... are you going to the thing later?",
			"uncertainty": "You aren't sure what ‘the thing’ is.",
			"meanings": [
				"A social event that was never clearly defined.",
				"Something most people seem to already know about.",
				"Alex may expect you to know without being told.",
				"Alex might be checking whether you feel included.",
			],
			"cue": "This may be an invitation. Asking directly could feel awkward, but guessing has its own cost.",
			"tips": [
				"It is okay not to know what Alex means.",
				"There is no response with zero social cost.",
				"Choose the answer you can afford today.",
			],
			"choices": [
				{
					"text": "Oh! Yeah, I'll be there.",
					"tag": "MASK",
					"mask_cost": 8,
					"deltas": {"social": 2},
					"result": "You answer smoothly before you know what you agreed to. Energy -8. Social +2.",
				},
				{
					"text": "What thing?",
					"tag": "DIRECT",
					"deltas": {"social": -3, "stability": -2},
					"result": "Alex pauses, then explains. You get the information, but the awkwardness lingers. Social -3. Stability -2.",
				},
				{
					"text": "I'm not sure what you mean.",
					"tag": "HONEST",
					"deltas": {"social": -1, "stability": 2},
					"result": "Alex realizes the event was never explained and fills you in. Social -1. Stability +2.",
				},
				{
					"text": "I don't remember hearing about anything.",
					"tag": "CAUTIOUS",
					"deltas": {"energy": -1, "social": -2, "stability": 1},
					"result": "Alex clarifies, but you spend energy softening the confusion. Energy -1. Social -2. Stability +1.",
				},
			],
			"next_index": 3,
			"next_time": "12:00 PM",
			"continue_text": "Lunch is approaching. The usual plan is about to change.",
			"continue_label": "CONTINUE TO LUNCH  ›",
		},
		{
			"id": "lunch_change",
			"title": "Lunch disruption",
			"location": "OFFICE — FRONT DESK",
			"character": "MAYA (TEAM LEAD)",
			"intro": "Maya catches the team on the way out.",
			"dialogue": "Quick change — the usual place is closed. We picked somewhere new. That works for everyone, right?",
			"uncertainty": "You had already planned what to order at the usual place.",
			"meanings": [
				"The plan has changed with almost no warning.",
				"The question sounds optional, but the group is already leaving.",
				"Asking for details may slow everyone down.",
			],
			"cue": "The group expects a quick answer. Agreeing protects the social flow, while the unknown restaurant costs stability.",
			"tips": [
				"A change of plan can be genuinely expensive.",
				"You can ask for information without rejecting the group.",
				"Eating separately is also a valid choice.",
			],
			"choices": [
				{
					"text": "Sure, anything works for me.",
					"tag": "MASK",
					"mask_cost": 10,
					"deltas": {"social": 2, "stability": -8, "sensory": 5},
					"result": "You hide the disruption and go with the group. Energy -10. Social +2. Stability -8. Sensory +5.",
				},
				{
					"text": "Can you send me the menu first?",
					"tag": "ASK FOR DETAILS",
					"deltas": {"social": -1, "stability": 3},
					"result": "A menu link gives the change some shape. Social -1. Stability +3.",
				},
				{
					"text": "Changes are hard for me. I need a minute.",
					"tag": "HONEST",
					"deltas": {"social": -2, "stability": 5},
					"result": "The group waits while you reset. It feels exposed, but you regain footing. Social -2. Stability +5.",
				},
				{
					"text": "I'll eat here and meet you afterward.",
					"tag": "OPT OUT",
					"deltas": {"energy": 4, "social": -4, "stability": 6},
					"result": "You protect your routine and recover alone. Energy +4. Social -4. Stability +6.",
				},
			],
			"next_index": 4,
			"next_time": "5:30 PM",
			"continue_text": "The workday ends. One bright grocery store stands between you and home.",
			"continue_label": "CONTINUE TO GROCERY STORE  ›",
		},
		{
			"id": "grocery_lights",
			"title": "Bright-light grocery run",
			"location": "GROCERY STORE — CHECKOUT",
			"character": "CASHIER",
			"intro": "The lights hum. The cashier starts bagging your groceries.",
			"dialogue": "Find everything okay today? Any fun plans tonight?",
			"uncertainty": "The words are simple. Producing the expected friendly answer is not.",
			"meanings": [
				"This is probably routine small talk.",
				"A short pleasant answer is expected, not a full account.",
				"Silence may be read as unfriendly even when you are overloaded.",
			],
			"cue": "You are close to home, but sensory load is high. Masking may speed up the interaction at an energy cost.",
			"tips": [
				"Short answers are still answers.",
				"You do not owe a stranger your remaining energy.",
				"The goal is to get home, not to perform perfectly.",
			],
			"choices": [
				{
					"text": "Yes, thanks! Just a quiet night at home.",
					"tag": "MASK",
					"mask_cost": 6,
					"deltas": {"social": 1, "sensory": 6},
					"result": "You produce the expected script while the lights keep humming. Energy -6. Social +1. Sensory +6.",
				},
				{
					"text": "I found everything. Thanks.",
					"tag": "BRIEF",
					"deltas": {"social": -1, "sensory": 3},
					"result": "The short answer gets you through checkout. Social -1. Sensory +3.",
				},
				{
					"text": "Sorry, I'm too overloaded to chat.",
					"tag": "HONEST",
					"deltas": {"social": -2, "stability": 3},
					"result": "The cashier nods and finishes quietly. Social -2. Stability +3.",
				},
				{
					"text": "Nod, pay, and focus on getting outside.",
					"tag": "NONVERBAL",
					"deltas": {"social": -3, "energy": 2},
					"result": "You conserve words and keep moving. Social -3. Energy +2.",
				},
			],
			"next_index": 5,
			"next_time": "6:15 PM",
			"continue_text": "You made it home. The door closes, and the day finally becomes quiet.",
			"continue_label": "GO HOME  ›",
		},
	]

static func encounter(encounter_id: String) -> Dictionary:
	for item: Dictionary in encounters():
		if str(item.get("id", "")) == encounter_id:
			return item
	return {}
