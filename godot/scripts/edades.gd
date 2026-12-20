extends RefCounted
## Life stages are independent of speech profiles. Existing voices are
## defaults only for people without a known age.
const CHILD := "kid"
const YOUNG := "young"
const ADULT := "adult"
const SENIOR := "old"
const YEARS := {"izan_pre":21,"ruben_macros":23,"julito":22,"victoria_heredia":18,
	"ruz_hijo":19,"abraham":14,"jonathan":19,"moha":20}

static func group(years: int, voice: String) -> String:
	if years<0:
		if voice=="kid":
			return CHILD
		return SENIOR if voice.begins_with("old") else ADULT
	if years<13:
		return CHILD
	if years<=25:
		return YOUNG
	return ADULT if years<60 else SENIOR
