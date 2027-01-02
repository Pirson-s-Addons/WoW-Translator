local ADDON_NAME, addonTable = ...
addonTable = addonTable or WoWTranslatorNS -- clientes < 3.0 no pasan argumentos

-- ==========================================
-- PLANTILLAS: VOCABULARIO DE ORIGEN (inglés)
-- ==========================================
-- Palabra del chat -> { tipo, valor }. Lo lee Core/Templates.lua para entender
-- el mensaje; las frases de salida van en Data/Plantillas/<idioma>.lua.
-- Las instancias, clases y ciudades no están aquí: salen de los diccionarios
-- de Data/ que ya existen.
local W = {}
local function add(kind, value, ...)
    for i = 1, select("#", ...) do W[select(i, ...)] = { kind, value } end
end

-- Palabras que deciden el tipo de mensaje
add("trig", "lfm", "lfm", "lfmore")
add("trig", "lfg", "lfg", "lfgroup", "lfp")
add("trig", "lf", "lf", "looking", "lfa")
add("trig", "need", "need", "needs", "nd")
add("trig", "wts", "wts", "selling", "sell")
add("trig", "wtb", "wtb", "buying", "buy")
add("trig", "wtt", "wtt")
add("trig", "pc", "pc")
add("trig", "recruit", "recruiting", "recruit", "recruits", "recrutting")
add("trig", "lfw", "lfw")
add("trig", "anyone", "anyone", "any", "anybody", "someone")

-- Roles (el valor es la clave de forma en Data/Plantillas/<idioma>.lua)
add("role", "tank", "tank", "tanks", "tnk", "tnak", "tanker", "tankk", "tanq")
add("role", "healer", "heal", "heals", "healer", "healers", "heler", "healr", "healz", "healers", "heals", "healar", "hlr", "heeler")
add("role", "dps", "dps", "dd", "dsp", "rdps", "mdps", "damage", "dpser", "dpss", "deeps")
add("all", true, "all")

-- Artesanos
add("artisan", "enchanter", "enchanter", "enchanters", "ench", "enchant", "encha", "enchaner", "enchanting")
add("artisan", "jewelcrafter", "jc", "jewelcrafter", "jeweler", "jeweller", "jcer")
add("artisan", "blacksmith", "bs", "blacksmith", "smith")
add("artisan", "alchemist", "alch", "alchemist", "alchy", "alchemy")
add("artisan", "tailor", "tailor", "tailoring")
add("artisan", "leatherworker", "lw", "leatherworker", "leatherworking")
add("artisan", "engineer", "engi", "engineer", "engineering", "eng")
add("artisan", "scribe", "scribe", "insc", "inscriptionist", "inscription")
add("artisan", "cook", "cook", "cooking")
add("artisan", "miner", "miner", "miners")
add("artisan", "skinner", "skinner", "skinners")
add("artisan", "herbalist", "herbalist", "herbalists")

-- Servicios
add("svc", "boost", "boost", "boosts", "boosting", "run", "runs", "carry", "carries")
add("svc", "port", "port", "ports", "portal", "portals", "tp")
add("svc", "summon", "summon", "summons", "sum", "summ", "sumon", "summ's")
add("svc", "water", "water", "food", "table", "mana biscuit")
add("svc", "lockpick", "lockpick", "lockpicking", "lockbox", "lockboxes", "pick", "box", "boxes")
add("svc", "rez", "rez", "res", "ress", "rezz", "resurrect")

-- Datos sueltos
add("diff", "normal", "nm", "normal", "norm")
add("diff", "heroic", "hc", "heroic", "hero", "h")
add("diff", "mythic", "mythic", "myth")
add("guild", true, "guild", "gld", "guilds")
add("quest", true, "quest", "quests", "q")
add("work", true, "work", "job", "jobs")
add("contact", true, "pst", "whisper", "w", "pm", "msg", "wisp", "/w")
add("inv", true, "inv", "invite", "invit")
add("go", true, "go", "asap", "now")
add("more", true, "more", "spot", "spots")
add("last", true, "last")
add("lvl", true, "lvl", "level", "lv", "lev")
add("mats", "mine", "have", "got")
add("mats", "mats", "mats", "materials", "mat")
add("mats", "yours", "your", "ur", "yours")
add("tips", true, "tips", "tip", "tipping")
add("free", true, "free")

-- Relleno: se acepta sin aportar nada
for _, w in ipairs({ "and", "&", "+", "for", "to", "the", "a", "an", "me", "my", "i", "pls", "plz",
    "please", "with", "then", "or", "of", "in", "at", "on", "we", "us", "you", "u", "is", "are",
    "x", "can", "who", "some", "few", "just", "also", "too", "ty", "thx", "-", "|", "!", ":)", "lets",
    "let's", "doing", "do", "group", "grp", "party", "people", "ppl", "player", "players", "fast",
    "quick", "chill", "help", "paying", "pay", "each", "ea", "raid", "team", "core", "roster",
    "our", "new", "active", "friendly", "looking", "join", "fresh", "full", "clear", "inc", "lf1", "from", "o/", "plus", "m+" }) do
    W[w] = W[w] or { "fill", true }
end

addonTable.TplWords = W

-- Frases fijas: el mensaje entero, ya normalizado (minúsculas, sin signos).
-- Patrón de Lua -> clave de frase; una captura numérica entra como {n}.
addonTable.TplFixed = {
    { "^any quests? to share$", "F_QUESTS_SHARE" },
    { "^anyone h[ae][sv]e? quests? to share$", "F_QUESTS_SHARE" },
    { "^quests? to share$", "F_QUESTS_SHARE" },
    { "^share quests?$", "F_QUESTS_SHARE" },
    { "^any quests?$", "F_ANY_QUEST" }, { "^anyone quests?$", "F_ANY_QUEST" }, { "^quests?$", "F_ANY_QUEST" },
    { "^inv pl[sz]$", "F_INV" }, { "^inv me$", "F_INV" }, { "^inv me pl[sz]$", "F_INV" },
    { "^x for inv$", "F_INV" }, { "^%+ for inv$", "F_INV" }, { "^1 for inv$", "F_INV" },
    { "^ginv$", "F_GINV" }, { "^ginv pl[sz]$", "F_GINV" }, { "^guild inv$", "F_GINV" },
    { "^guild inv pl[sz]$", "F_GINV" }, { "^g inv pl[sz]$", "F_GINV" },
    { "^do you want to join my guild$", "F_GUILD_JOIN" }, { "^want to join my guild$", "F_GUILD_JOIN" },
    { "^wanna join my guild$", "F_GUILD_JOIN" }, { "^do you want to join our guild$", "F_GUILD_JOIN" },
    { "^want to join our guild$", "F_GUILD_JOIN" }, { "^wanna join our guild$", "F_GUILD_JOIN" },
    { "^are you looking for a guild$", "F_GUILD_ASK" }, { "^r u looking for a guild$", "F_GUILD_ASK" },
    { "^welcome to the guild$", "F_GUILD_WELCOME" },
    { "^ready$", "F_READY" }, { "^rdy$", "F_READY" }, { "^everyone ready$", "F_READY" },
    { "^all ready$", "F_READY" }, { "^r$", "F_READY" },
    { "^wait for mana$", "F_WAIT_MANA" }, { "^mana pl[sz]$", "F_WAIT_MANA" }, { "^wait mana$", "F_WAIT_MANA" },
    { "^need mana$", "F_NEED_MANA" }, { "^oom$", "F_NEED_MANA" },
    { "^go next$", "F_GO_NEXT" }, { "^next$", "F_GO_NEXT" }, { "^next boss$", "F_GO_NEXT" },
    { "^1 more pull$", "F_ONE_MORE_PULL" }, { "^one more pull$", "F_ONE_MORE_PULL" },
    { "^group up$", "F_GROUP_UP" }, { "^grp up$", "F_GROUP_UP" }, { "^wanna group$", "F_GROUP_UP" },
    { "^want to group$", "F_GROUP_UP" },
    { "^need help$", "F_NEED_HELP" }, { "^anyone need help$", "F_NEED_HELP" },
    { "^any rez$", "F_ANY_REZ" }, { "^any res$", "F_ANY_REZ" }, { "^rez pl[sz]$", "F_ANY_REZ" },
    { "^res pl[sz]$", "F_ANY_REZ" }, { "^need rez$", "F_ANY_REZ" }, { "^need res$", "F_ANY_REZ" },
    { "^pull in (%d+)$", "F_PULL_IN" }, { "^pulling in (%d+)$", "F_PULL_IN" }, { "^pull (%d+)$", "F_PULL_IN" },
    { "^brb (%d+) ?min$", "F_BRB_MIN" }, { "^brb (%d+) ?mins$", "F_BRB_MIN" }, { "^brb (%d+) ?m$", "F_BRB_MIN" },
    { "^wait$", "F_WAIT" }, { "^1 sec$", "F_WAIT" }, { "^sec$", "F_WAIT" }, { "^wait pl[sz]$", "F_WAIT" },
    { "^1 min$", "F_WAIT" },
    { "^ty all$", "F_THANKS" },
    { "^thanks all$", "F_THANKS" },
    { "^thx all$", "F_THANKS" },
    { "^ty everyone$", "F_THANKS" },
    { "^ty guys$", "F_THANKS" },
    { "^ty for the group$", "F_THANKS" },
    { "^ty for the run$", "F_THANKS" },
    { "^ty for the help$", "F_THANKS" },
    { "^ty for the invite$", "F_THANKS" },
    { "^thanks for the group$", "F_THANKS" },
    { "^thanks for the run$", "F_THANKS" },
    { "^thanks for the help$", "F_THANKS" },
    { "^thanks for the invite$", "F_THANKS" },
    { "^gg all$", "F_GOODBYE" },
    { "^gg wp$", "F_GOODBYE" },
    { "^ggwp$", "F_GOODBYE" },
    { "^gg guys$", "F_GOODBYE" },
    { "^gg everyone$", "F_GOODBYE" },
    { "^brb$", "F_BRB" },
    { "^bbl$", "F_BRB" },
    { "^bbs$", "F_BRB" },
    { "^afk brb$", "F_BRB" },
    { "^summon pl[sz]$", "F_SUMMON_ME" },
    { "^sum pl[sz]$", "F_SUMMON_ME" },
    { "^summ pl[sz]$", "F_SUMMON_ME" },
    { "^summon me$", "F_SUMMON_ME" },
    { "^summon me pl[sz]$", "F_SUMMON_ME" },
    { "^need summon$", "F_SUMMON_ME" },
    { "^msos$", "F_LOOT" },
    { "^ms over os$", "F_LOOT" },
    { "^pass$", "F_LOOT_PASS" },
    { "^i pass$", "F_LOOT_PASS" },
    { "^gtg$", "F_LEAVE" },
    { "^g2g$", "F_LEAVE" },
    { "^leaving$", "F_LEAVE" },
    { "^have to go$", "F_LEAVE" },
    { "^i have to go$", "F_LEAVE" },
    { "^wipe$", "F_WIPE" },
    { "^wiped$", "F_WIPE" },
    { "^we wiped$", "F_WIPE" },
    { "^sry$", "F_SORRY" },
    { "^sorry$", "F_SORRY" },
    { "^soz$", "F_SORRY" },
    { "^my bad$", "F_SORRY" },
    { "^sry all$", "F_SORRY" },
    { "^sorry all$", "F_SORRY" },
    { "^np$", "F_NOTHING" },
    { "^no problem$", "F_NOTHING" },
    { "^no worries$", "F_NOTHING" },
    { "^hi$", "F_HELLO" },
    { "^hello$", "F_HELLO" },
    { "^hey$", "F_HELLO" },
    { "^hi all$", "F_HELLO" },
    { "^hello all$", "F_HELLO" },
    { "^hey all$", "F_HELLO" },
    { "^hi guys$", "F_HELLO" },
    { "^hi everyone$", "F_HELLO" },
    { "^hello everyone$", "F_HELLO" },
    { "^o$", "F_HELLO" },
    { "^x for raid$", "F_FORM_RAID" },
    { "^%+ for raid$", "F_FORM_RAID" },
    { "^1 for raid$", "F_FORM_RAID" },
    { "^x for run$", "F_FORM_RAID" },
    { "^%+ for run$", "F_FORM_RAID" },
    { "^heal pl[sz]$", "F_NEED_HEAL" },
    { "^heals pl[sz]$", "F_NEED_HEAL" },
    { "^heal me$", "F_NEED_HEAL" },
    { "^heal me pl[sz]$", "F_NEED_HEAL" },
    { "^follow me$", "F_FOLLOW_ME" },
    { "^follow$", "F_FOLLOW_ME" },
    { "^follow pl[sz]$", "F_FOLLOW_ME" },
    { "^stop$", "F_STOP" },
    { "^hold$", "F_STOP" },
    { "^hold on$", "F_STOP" },
    { "^dont pull$", "F_STOP" },
    { "^dont pull yet$", "F_STOP" },
    { "^relog$", "F_RELOG" },
    { "^relogging$", "F_RELOG" },
    { "^brb relog$", "F_RELOG" },
    { "^relog pl[sz]$", "F_RELOG" },
}

-- Frases con un hueco de texto libre ({n}): solo se prueban si el mensaje no encaja en ninguna plantilla.
addonTable.TplFixedText = {
    { "^where is (.+)$", "F_WHERE_IS", true },
    { "^wheres (.+)$", "F_WHERE_IS", true },
    { "^how to get to (.+)$", "F_HOW_GET", true },
    { "^how do i get to (.+)$", "F_HOW_GET", true },
    { "^anyone for (.+)$", "F_ANY_X", true },
    { "^anyone doing (.+)$", "F_ANY_X", true },
    { "^anyone up for (.+)$", "F_ANY_X", true },
}
