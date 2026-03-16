## Pure data constants for Otto: Game of Life.
## No mutable state. No signals. Only read from here, never write.
extends Node

# ─────────────────────────────────────────────
# COLOR PALETTE
# ─────────────────────────────────────────────
const COLOR_APP_BG: Color            = Color("#0a0f1e")
const COLOR_SKY_TOP: Color           = Color("#87CEEB")
const COLOR_SKY_MID: Color           = Color("#b8e4f7")
const COLOR_SKY_BOTTOM: Color        = Color("#d4f0a0")
const COLOR_GROUND_BASE: Color       = Color("#5a8a3a")
const COLOR_GROUND_LIGHT: Color      = Color("#6aaa45")
const COLOR_GROUND_DARK: Color       = Color("#4a7a2a")
const COLOR_ROAD: Color              = Color("#7a7a8a")
const COLOR_ROAD_MARK: Color         = Color(1.0, 1.0, 0.863, 0.7)
const COLOR_SIDEWALK: Color          = Color("#c8b89a")
const COLOR_SHADOW: Color            = Color(0.078, 0.118, 0.039, 0.25)
const COLOR_BUILDING_WHITE: Color    = Color("#f5f0e8")
const COLOR_BUILDING_CREAM: Color    = Color("#e8dfc8")
const COLOR_HUD_BG: Color            = Color(0.047, 0.071, 0.110, 0.95)
const COLOR_CARD_START: Color        = Color("#0f1a2e")
const COLOR_CARD_END: Color          = Color("#0a1020")
const COLOR_GOLD: Color              = Color("#f5c842")
const COLOR_GOLD_DARK: Color         = Color("#e0a820")
const COLOR_SUCCESS: Color           = Color("#6fcf97")
const COLOR_GREEN_DARK: Color        = Color("#27ae60")
const COLOR_DANGER: Color            = Color("#eb5757")
const COLOR_SOFT_BLUE: Color         = Color("#56ccf2")
const COLOR_PURPLE: Color            = Color("#bc80bd")
const COLOR_HEALTH_ORANGE: Color     = Color("#fc8d59")
const COLOR_TEXT_PRIMARY: Color      = Color("#ffffff")
const COLOR_TEXT_SECONDARY: Color    = Color("#a0aec0")

# ─────────────────────────────────────────────
# GAME CONSTANTS
# ─────────────────────────────────────────────
const ACTIONS_PER_MONTH: int = 4
const GRID_SIZE: int = 20

const STARTING_STATS: Dictionary = {
	"finances": 30,
	"health": 70,
	"mental": 65,
	"relationships": 50
}

## Monthly decay applied at end of each month before summary.
const DECAY: Dictionary = {
	"finances": -5,
	"health": -3,
	"mental": -4,
	"relationships": -5
}

## Per-stat display colors.
const STAT_COLORS: Dictionary = {
	"finances":      Color("#f5c842"),
	"health":        Color("#fc8d59"),
	"mental":        Color("#bc80bd"),
	"relationships": Color("#56ccf2")
}

## Per-stat display icons (drawn procedurally — these are type tags).
const STAT_ICONS: Dictionary = {
	"finances":      "coin",
	"health":        "heart",
	"mental":        "brain",
	"relationships": "people"
}

# ─────────────────────────────────────────────
# AVATAR DEFINITIONS
# ─────────────────────────────────────────────
const AVATAR_DATA: Array = [
	{ "skin_tone": Color("#FDBCB4"), "hair_color": Color("#5a3825"), "shirt_color": Color("#3a86ff") },
	{ "skin_tone": Color("#C68642"), "hair_color": Color("#1a1a1a"), "shirt_color": Color("#ff6b6b") },
	{ "skin_tone": Color("#8D5524"), "hair_color": Color("#1a1a1a"), "shirt_color": Color("#06d6a0") },
	{ "skin_tone": Color("#FDDBB4"), "hair_color": Color("#c4883a"), "shirt_color": Color("#f72585") }
]

# ─────────────────────────────────────────────
# BUILDING DEFINITIONS
# ─────────────────────────────────────────────
## Each entry: id, name, col, row, tile_w, tile_d, height, wall_color,
## roof_color, accent, type (peaked/flat/park).
const BUILDING_DEFS: Array = [
	{
		"id": "home", "name": "Home",
		"col": 3, "row": 12, "tile_w": 2, "tile_d": 2, "height": 40,
		"wall_color": Color("#e8dfc8"), "roof_color": Color("#c0392b"),
		"accent": Color("#7EC8A4"), "type": "peaked"
	},
	{
		"id": "workplace", "name": "Workplace",
		"col": 13, "row": 3, "tile_w": 3, "tile_d": 2, "height": 80,
		"wall_color": Color("#d4e8f8"), "roof_color": Color("#4a6fa5"),
		"accent": Color("#6BAED6"), "type": "flat"
	},
	{
		"id": "bank", "name": "Bank",
		"col": 14, "row": 12, "tile_w": 3, "tile_d": 3, "height": 55,
		"wall_color": Color("#f5f0e8"), "roof_color": Color("#8a7a5a"),
		"accent": Color("#f5c842"), "type": "flat"
	},
	{
		"id": "gym", "name": "Gym",
		"col": 4, "row": 4, "tile_w": 2, "tile_d": 2, "height": 45,
		"wall_color": Color("#e8f0f8"), "roof_color": Color("#2c3e50"),
		"accent": Color("#FC8D59"), "type": "flat"
	},
	{
		"id": "bar", "name": "Bar",
		"col": 10, "row": 14, "tile_w": 2, "tile_d": 2, "height": 38,
		"wall_color": Color("#e8d5c0"), "roof_color": Color("#5a3a2a"),
		"accent": Color("#BC80BD"), "type": "flat"
	},
	{
		"id": "casino", "name": "Casino",
		"col": 16, "row": 16, "tile_w": 3, "tile_d": 2, "height": 60,
		"wall_color": Color("#1a1a3a"), "roof_color": Color("#2d2d5a"),
		"accent": Color("#f5c842"), "type": "flat"
	},
	{
		"id": "hospital", "name": "Hospital",
		"col": 7, "row": 2, "tile_w": 3, "tile_d": 2, "height": 60,
		"wall_color": Color("#f8f8f8"), "roof_color": Color("#d0d0d8"),
		"accent": Color("#eb5757"), "type": "flat"
	},
	{
		"id": "park", "name": "Park",
		"col": 10, "row": 9, "tile_w": 3, "tile_d": 3, "height": 0,
		"wall_color": Color("#6aba50"), "roof_color": Color("#78ca5a"),
		"accent": Color("#6fcf97"), "type": "park"
	},
	{
		"id": "friends", "name": "Friends House",
		"col": 2, "row": 16, "tile_w": 2, "tile_d": 2, "height": 40,
		"wall_color": Color("#dde8d0"), "roof_color": Color("#4a7a4a"),
		"accent": Color("#56ccf2"), "type": "peaked"
	}
]

# ─────────────────────────────────────────────
# ALL 27 SCENARIOS
# ─────────────────────────────────────────────
## Keyed by building id. Each value: Array of 3 scenario Dicts.
## Choice fields: label, impacts (Dict), button_type, random (null or threshold/win/lose).
const SCENARIOS: Dictionary = {
	"home": [
		{
			"title": "Rent Is Due",
			"body": "Your rent of $750 is due at the end of the month. Your account is tight but you can just cover it. Your landlord also mentioned a lease renewal coming up.",
			"choices": [
				{ "label": "Pay rent on time", "impacts": { "finances": -12, "mental": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Skip this month", "impacts": { "mental": -18, "relationships": -8 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Noisy Neighbor",
			"body": "The neighbor above you has been blasting music until 2am every night. You are losing sleep and your focus is completely slipping.",
			"choices": [
				{ "label": "Knock and talk it out", "impacts": { "mental": 12, "relationships": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Buy earplugs and endure", "impacts": { "finances": -4, "mental": -8 }, "button_type": "alternative", "random": null },
				{ "label": "Call building management", "impacts": { "mental": 8, "relationships": -6 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Takeout Habit",
			"body": "You have been ordering takeout every day this week. It is convenient but expensive and your energy levels are noticeably worse.",
			"choices": [
				{ "label": "Cook at home for the rest of the month", "impacts": { "finances": 8, "health": 10, "mental": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Keep ordering — you deserve the convenience", "impacts": { "finances": -14, "health": -8 }, "button_type": "risky", "random": null }
			]
		}
	],
	"workplace": [
		{
			"title": "Overtime Offer",
			"body": "Your manager asks if you will work this Saturday for time and a half — an extra $280. But you had plans with friends and your body needs rest.",
			"choices": [
				{ "label": "Work overtime", "impacts": { "finances": 18, "health": -10, "relationships": -12 }, "button_type": "recommended", "random": null },
				{ "label": "Decline and keep your plans", "impacts": { "relationships": 10, "mental": 8 }, "button_type": "alternative", "random": null },
				{ "label": "Negotiate — just the morning shift", "impacts": { "finances": 8, "health": -4, "relationships": -4 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Workplace Conflict",
			"body": "A coworker took credit for your idea in front of your manager again. You are furious. It has happened three times and your manager does not notice.",
			"choices": [
				{ "label": "Speak to the coworker directly", "impacts": { "mental": 14, "finances": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Report it to HR", "impacts": { "mental": 8, "relationships": -10, "finances": 8 }, "button_type": "alternative", "random": null },
				{ "label": "Say nothing and let it go", "impacts": { "mental": -16 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Performance Review",
			"body": "Your six month review is today. Mostly positive but your communication needs improvement. A small raise is being considered.",
			"choices": [
				{ "label": "Accept feedback and ask for the raise", "impacts": { "finances": 14, "mental": 10 }, "button_type": "recommended", "random": null },
				{ "label": "Push back and defend yourself", "impacts": { "finances": -6, "mental": -8 }, "button_type": "risky", "random": null },
				{ "label": "Accept and ask for a development plan", "impacts": { "mental": 15, "finances": 6 }, "button_type": "alternative", "random": null }
			]
		}
	],
	"bank": [
		{
			"title": "No Emergency Fund",
			"body": "A financial advisor points out you have zero emergency savings. If anything unexpected happens you would be in serious trouble.",
			"choices": [
				{ "label": "Open a savings account, auto-deposit $100/month", "impacts": { "finances": -8, "mental": 14 }, "button_type": "recommended", "random": null },
				{ "label": "Invest $200 in a low-risk ETF fund", "impacts": { "finances": -10, "mental": 10 }, "button_type": "alternative", "random": null },
				{ "label": "Do nothing — deal with it later", "impacts": { "mental": -12 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "First Credit Card",
			"body": "The bank offers your first credit card with a $1,500 limit at 22% APR. Responsible use builds credit but misuse creates debt.",
			"choices": [
				{ "label": "Accept and pay in full every month", "impacts": { "finances": 12, "mental": 6 }, "button_type": "recommended", "random": null },
				{ "label": "Accept without a payoff plan", "impacts": { "finances": -15, "mental": -10 }, "button_type": "risky", "random": null },
				{ "label": "Decline — too risky right now", "impacts": { "mental": 4 }, "button_type": "alternative", "random": null }
			]
		},
		{
			"title": "Car Loan",
			"body": "A $3,000 loan to buy a used car would cut your commute in half and open better-paying jobs but adds monthly payments for a year.",
			"choices": [
				{ "label": "Take the loan and get the car", "impacts": { "finances": -10, "mental": 10, "health": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Buy a secondhand bike instead", "impacts": { "finances": -4, "health": 14 }, "button_type": "alternative", "random": null },
				{ "label": "Keep taking the bus", "impacts": { "mental": -8 }, "button_type": "risky", "random": null }
			]
		}
	],
	"gym": [
		{
			"title": "Personal Trainer",
			"body": "A trainer offers a custom program for $200/month. You have been struggling to see results on your own for two months.",
			"choices": [
				{ "label": "Hire the trainer for 3 months", "impacts": { "finances": -16, "health": 22 }, "button_type": "recommended", "random": null },
				{ "label": "Buy a $25 workout guide book", "impacts": { "finances": -3, "health": 10 }, "button_type": "alternative", "random": null },
				{ "label": "Stick with current routine", "impacts": { "health": 5 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Injury Warning",
			"body": "Your knee has been aching before workouts. You want to hit a new personal record today but your body is sending clear warning signals.",
			"choices": [
				{ "label": "Rest and recover — skip today", "impacts": { "health": 16, "mental": 8 }, "button_type": "recommended", "random": null },
				{ "label": "Do a light workout to stay consistent", "impacts": { "health": 8, "mental": 6 }, "button_type": "alternative", "random": null },
				{ "label": "Push through for the record", "impacts": { "mental": 8, "health": -20 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Morning Workout Crew",
			"body": "A regular at the gym invites you to their 5:30am group. You would have accountability partners but need to wake up 90 minutes earlier every day.",
			"choices": [
				{ "label": "Join the morning group", "impacts": { "relationships": 16, "health": 12, "mental": -6 }, "button_type": "recommended", "random": null },
				{ "label": "Decline but stay friendly", "impacts": { "health": 5, "relationships": 3 }, "button_type": "alternative", "random": null },
				{ "label": "Suggest an evening meetup", "impacts": { "relationships": 10, "health": 8 }, "button_type": "risky", "random": null }
			]
		}
	],
	"bar": [
		{
			"title": "Friday Night Out",
			"body": "Your coworkers are heading out for drinks. You are exhausted and low on cash but have turned down every invitation for three weeks.",
			"choices": [
				{ "label": "Go out and have a couple drinks", "impacts": { "relationships": 18, "finances": -14, "health": -6 }, "button_type": "recommended", "random": null },
				{ "label": "Go but only drink water", "impacts": { "relationships": 12, "finances": -5 }, "button_type": "alternative", "random": null },
				{ "label": "Stay home again", "impacts": { "mental": -12, "relationships": -14 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "One Drink Too Many",
			"body": "What started as two drinks became five. The night was fun but your card was charged $90 you did not plan for. You wake up with a headache.",
			"choices": [
				{ "label": "Accept it, adjust budget, and learn", "impacts": { "finances": -18, "health": -8, "mental": 10 }, "button_type": "recommended", "random": null },
				{ "label": "Feel guilty and spiral", "impacts": { "finances": -18, "mental": -18, "health": -8 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Unexpected Networking",
			"body": "You get into a great conversation with someone who works at a company you admire. They mention they are hiring and seem interested in your background.",
			"choices": [
				{ "label": "Exchange contact info and follow up Monday", "impacts": { "finances": 16, "relationships": 12 }, "button_type": "recommended", "random": null },
				{ "label": "Great conversation but forget to follow up", "impacts": { "relationships": 8, "finances": -10 }, "button_type": "alternative", "random": null },
				{ "label": "Aggressively pitch yourself on the spot", "impacts": { "relationships": -10, "finances": 6 }, "button_type": "risky", "random": null }
			]
		}
	],
	"casino": [
		{
			"title": "Up $120",
			"body": "You have been at the slots for an hour and you are up $120. Your ride home leaves in 30 minutes. Every instinct says keep going.",
			"choices": [
				{ "label": "Cash out and leave — take the win", "impacts": { "finances": 14, "mental": 12 }, "button_type": "recommended", "random": null },
				{ "label": "Play a few more rounds", "impacts": {}, "button_type": "alternative", "random": { "threshold": 0.5, "win": { "finances": 10, "mental": 8 }, "lose": { "finances": -20, "mental": -14 } } },
				{ "label": "Double down — go big", "impacts": {}, "button_type": "risky", "random": { "threshold": 0.75, "win": { "finances": 30, "mental": 15 }, "lose": { "finances": -30, "mental": -20 } } }
			]
		},
		{
			"title": "Down $200",
			"body": "You have lost $200. Someone whispers about a card game in the back room claiming it is a sure thing. Something about this feels very wrong.",
			"choices": [
				{ "label": "Walk away and accept the loss", "impacts": { "mental": 14 }, "button_type": "recommended", "random": null },
				{ "label": "Try to win it back", "impacts": {}, "button_type": "risky", "random": { "threshold": 0.35, "win": { "finances": 15, "mental": 5 }, "lose": { "finances": -20, "mental": -18 } } },
				{ "label": "Call a friend to come get you", "impacts": { "relationships": 14, "mental": 12 }, "button_type": "alternative", "random": null }
			]
		},
		{
			"title": "Won $350 at Poker",
			"body": "An incredible night — you won $350. You are feeling invincible. Your rideshare arrives in 15 minutes. The table pressures you to stay for one more round.",
			"choices": [
				{ "label": "Cash out and leave immediately", "impacts": { "finances": 22, "mental": 16 }, "button_type": "recommended", "random": null },
				{ "label": "One more round", "impacts": {}, "button_type": "risky", "random": { "threshold": 0.5, "win": { "finances": 20, "mental": 10 }, "lose": { "finances": -28, "mental": -18 } } },
				{ "label": "Buy everyone a round of drinks", "impacts": { "finances": 12, "relationships": 14 }, "button_type": "alternative", "random": null }
			]
		}
	],
	"hospital": [
		{
			"title": "Overdue Checkup",
			"body": "It has been over a year since you saw a doctor. You feel okay but a routine visit costs $120 with your basic insurance copay.",
			"choices": [
				{ "label": "Book the appointment and go this week", "impacts": { "finances": -10, "health": 20, "mental": 8 }, "button_type": "recommended", "random": null },
				{ "label": "Schedule it for next month", "impacts": { "mental": 3 }, "button_type": "alternative", "random": null },
				{ "label": "Skip it — you feel fine", "impacts": { "health": -12, "mental": -8 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Woke Up Sick",
			"body": "You woke up with a fever of 101 and body aches. You have an important presentation. No official sick day policy means missing costs you a day's pay.",
			"choices": [
				{ "label": "Stay home and rest", "impacts": { "health": 18, "finances": -8, "mental": 10 }, "button_type": "recommended", "random": null },
				{ "label": "Push through and go to work", "impacts": { "health": -22, "finances": 8, "relationships": -8 }, "button_type": "risky", "random": null },
				{ "label": "Work from home if possible", "impacts": { "health": 8, "finances": 4, "mental": 6 }, "button_type": "alternative", "random": null }
			]
		},
		{
			"title": "Mental Health Check",
			"body": "The doctor notices signs of stress and anxiety. She recommends therapy. Your insurance covers 6 sessions per year at no cost.",
			"choices": [
				{ "label": "Book a therapy session", "impacts": { "mental": 22, "relationships": 5 }, "button_type": "recommended", "random": null },
				{ "label": "Say you are fine and decline", "impacts": { "mental": -14 }, "button_type": "risky", "random": null },
				{ "label": "Ask for self-help recommendations", "impacts": { "mental": 10 }, "button_type": "alternative", "random": null }
			]
		}
	],
	"park": [
		{
			"title": "Clear Morning",
			"body": "It is a cool clear morning and the trail is empty. You have 45 minutes before work. A run would set the tone for your whole day.",
			"choices": [
				{ "label": "Go for a 30 minute run", "impacts": { "health": 16, "mental": 12 }, "button_type": "recommended", "random": null },
				{ "label": "Sit quietly and breathe", "impacts": { "mental": 10, "health": 4 }, "button_type": "alternative", "random": null },
				{ "label": "Sit and scroll your phone", "impacts": { "mental": -6 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Community Cleanup",
			"body": "A free neighborhood cleanup event is happening. Volunteers get a free lunch and you would meet new people from the neighborhood.",
			"choices": [
				{ "label": "Join the event for the full morning", "impacts": { "relationships": 18, "mental": 12, "health": 8 }, "button_type": "recommended", "random": null },
				{ "label": "Watch but do not participate", "impacts": { "relationships": 4, "mental": 4 }, "button_type": "alternative", "random": null },
				{ "label": "Head home — not your thing", "impacts": { "mental": -5, "relationships": -4 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Moment of Clarity",
			"body": "Twenty minutes by the pond with no phone. You realize you have been running on empty for months and something has to change.",
			"choices": [
				{ "label": "Write down a real plan", "impacts": { "mental": 20, "finances": 8 }, "button_type": "recommended", "random": null },
				{ "label": "Call a friend and talk it through", "impacts": { "mental": 14, "relationships": 14 }, "button_type": "alternative", "random": null },
				{ "label": "Shake it off and stay busy", "impacts": { "mental": -14 }, "button_type": "risky", "random": null }
			]
		}
	],
	"friends": [
		{
			"title": "Game Night",
			"body": "Your friend is hosting a casual game night with 6 people including new faces. It is free but runs late and you have an early shift tomorrow.",
			"choices": [
				{ "label": "Go and stay until the end", "impacts": { "relationships": 20, "mental": 12, "health": -8 }, "button_type": "recommended", "random": null },
				{ "label": "Go but leave by 10pm", "impacts": { "relationships": 12, "mental": 8, "health": -3 }, "button_type": "alternative", "random": null },
				{ "label": "Skip it — you need sleep", "impacts": { "relationships": -14, "mental": -10, "health": 5 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "Friend Needs $150",
			"body": "Your close friend texts asking to borrow $150 until next week. They say it is urgent. Your budget is tight but you could manage it.",
			"choices": [
				{ "label": "Lend the money", "impacts": { "relationships": 18, "finances": -15 }, "button_type": "recommended", "random": null },
				{ "label": "Help them find another solution", "impacts": { "relationships": 10 }, "button_type": "alternative", "random": null },
				{ "label": "Tell them you cannot afford it", "impacts": { "relationships": -10 }, "button_type": "risky", "random": null }
			]
		},
		{
			"title": "An Honest Conversation",
			"body": "Your friend opens up about struggling. The conversation shifts and you realize you have been bottling up your own stress for months.",
			"choices": [
				{ "label": "Open up fully and be honest", "impacts": { "mental": 24, "relationships": 20 }, "button_type": "recommended", "random": null },
				{ "label": "Listen but keep your guard up", "impacts": { "relationships": 12, "mental": 6 }, "button_type": "alternative", "random": null },
				{ "label": "Deflect with humor and change the subject", "impacts": { "relationships": 5, "mental": -14 }, "button_type": "risky", "random": null }
			]
		}
	]
}


## Returns a random scenario index for a given building id.
func get_random_scenario_index(building_id: String) -> int:
	return randi() % 3


## Returns the scenario dict for a building id and scenario index.
func get_scenario(building_id: String, index: int) -> Dictionary:
	if not SCENARIOS.has(building_id):
		push_error("GameData: unknown building_id '%s'" % building_id)
		return {}
	var arr: Array = SCENARIOS[building_id]
	return arr[clampi(index, 0, arr.size() - 1)]


## Returns the building def dict for a given id.
func get_building_def(building_id: String) -> Dictionary:
	for def: Dictionary in BUILDING_DEFS:
		if def["id"] == building_id:
			return def
	push_error("GameData: unknown building id '%s'" % building_id)
	return {}
