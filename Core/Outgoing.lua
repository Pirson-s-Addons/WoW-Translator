local ADDON_NAME, addonTable = ...
addonTable = addonTable or WoWTranslatorNS -- clientes < 3.0 no pasan argumentos

-- ==========================================
-- MOTOR INVERSO (redactar en inglés)
-- ==========================================
-- Al revés que Core/Translator.lua: SUSTITUYE el término del idioma destino por
-- su original inglés en vez de anotarlo, porque el resultado va a la caja de
-- chat para que lo envíe el jugador.
--
-- El índice se construye la primera vez que se usa /wt en: son otras ~5.800
-- entradas de memoria y la mayoría de jugadores no redactará nunca en inglés.

local MasterDict = addonTable.MasterDict
local MultiWordPatterns = addonTable.MultiWordPatterns

local ipairs, pairs, type = ipairs, pairs, type
local string_find, string_gmatch, string_gsub, string_lower, string_match =
    string.find, string.gmatch, string.gsub, string.lower, string.match
local string_byte, string_char, string_sub = string.byte, string.char, string.sub
local table_sort = table.sort

-- Aquí el texto de entrada está en el idioma destino, así que viene lleno de
-- acentos. "[%a%d']+" no vale: %a solo casa letras ASCII y partiría "Potrzebuję"
-- en "Potrzebuj" + "", dejando la palabra sin encontrar. Los bytes altos son
-- siempre continuación de un carácter UTF-8, así que entran en la clase.
local WORD = "[%w'\128-\255]+"

local ReverseDict = {}    -- traducción -> término original
local ReverseText = {}    -- traducción en minúsculas -> como se escribe
local ReverseByFirst = {} -- primera palabra -> { traducciones de varias palabras }
local builtVersion        -- versión del diccionario con la que se construyó

local function Build()
    wipe(ReverseDict)
    wipe(ReverseText)
    wipe(ReverseByFirst)

    -- Ojo: el número de palabras cambia de sentido respecto al motor normal. Un
    -- término de una palabra puede traducirse por varias ("wipe" -> "Muerte
    -- total") y al revés, así que aquí manda la traducción, no el original.
    local function add(translation, source)
        local key = string_lower(translation)
        local current = ReverseDict[key]
        if current then
            -- Varios originales caen en la misma traducción ("tank" y "tanks" ->
            -- "Tanque"). pairs() no tiene orden estable, así que sin un criterio
            -- explícito /wt en devolvería uno u otro según la sesión: gana el
            -- más corto y, a igualdad, el primero alfabéticamente.
            if #current < #source or (#current == #source and current <= source) then return end
            ReverseDict[key] = source -- la clave ya está en su bucket, solo cambia el destino
            return
        end

        ReverseDict[key] = source
        ReverseText[key] = translation
        if string_find(key, " ", 1, true) then
            local first = string_match(key, WORD)
            if first then
                local bucket = ReverseByFirst[first]
                if not bucket then
                    bucket = {}
                    ReverseByFirst[first] = bucket
                end
                bucket[#bucket + 1] = key
            end
        end
    end

    for source, translation in pairs(MasterDict) do add(translation, source) end
    for source, translation in pairs(MultiWordPatterns) do add(translation, source) end

    for _, bucket in pairs(ReverseByFirst) do
        table_sort(bucket, function(a, b) return #a > #b end)
    end

    builtVersion = addonTable.dictVersion
end

-- string.lower solo baja ASCII: aquí también las latinas con tilde y el cirílico,
-- para que ";грац" case con "Грац..." y ";éch" con "Échange".
local function Fold(s)
    s = string_lower(s)
    s = string_gsub(s, "\195([\128-\158])", function(c)
        if c == "\151" then return "\195" .. c end -- el signo ×
        return "\195" .. string_char(string_byte(c) + 32)
    end)
    s = string_gsub(s, "\208([\144-\159])", function(c) return "\208" .. string_char(string_byte(c) + 32) end)
    s = string_gsub(s, "\208([\160-\175])", function(c) return "\209" .. string_char(string_byte(c) - 32) end)
    return (string_gsub(s, "\208\129", "\209\145")) -- Ё
end
addonTable.FoldCase = Fold

-- ------------------------------------------
-- FRASES COMPLETAS
-- ------------------------------------------
-- Las de Data/Plantillas sin huecos, del idioma destino al inglés: fn(frase, inglés).
local EXTRA_PHRASES = { LFG = true, LF_GUILD = true, GUILD_RECRUIT_ANY = true }

local function EachPhrase(fn)
    local target = WoWTranslatorDB.targetLocale or "esES"
    local all = addonTable.Plantillas or {}
    local EN = all.enUS
    local P = all[target] or (target == "esMX" and all.esES)
    if not (EN and P) or P == EN then return end
    local keys = {}
    for k, v in pairs(EN) do
        if type(v) == "string" and (string_find(k, "^F_") or string_find(k, "^S_") or EXTRA_PHRASES[k])
            and not string_find(v, "{", 1, true) and type(P[k]) == "string" then
            keys[#keys + 1] = k
        end
    end
    table_sort(keys)
    for _, k in ipairs(keys) do fn(P[k], EN[k]) end
end

local PLAIN = {}
for base, list in pairs({ a = "àáâãäåąă", c = "çćč", d = "ď", e = "èéêëęě", g = "ğ", i = "ìíîïı", l = "ł",
    n = "ñńň", o = "òóôõöő", r = "ř", s = "śšş", t = "ť", u = "ùúûüůű", y = "ýÿ", z = "źżž" }) do
    for char in string_gmatch(list, "[\194-\197][\128-\191]") do PLAIN[char] = base end
end
local SIGNS = { "¿", "¡", "？", "！", "。", "，", "、", "؟", "،", "।" }

-- Para comparar frases: solo las letras, porque en el chat casi nadie pone
-- tildes ni signos ("me invitais a la hermandad").
local function PhraseKey(s)
    s = Fold(s)
    for _, sign in ipairs(SIGNS) do s = string_gsub(s, sign, "") end
    s = string_gsub(s, "[%p%s]", "")
    return (string_gsub(s, "[\194-\197][\128-\191]", PLAIN))
end

local function WholePhrase(text)
    local key, found = PhraseKey(text), nil
    if key == "" then return end
    EachPhrase(function(phrase, english)
        if not found and PhraseKey(phrase) == key then found = english end
    end)
    return found
end

-- Devuelve el texto, si ha cambiado algo y si han quedado palabras sin traducir.
function addonTable.TranslateOutgoing(text)
    local whole = WholePhrase(text)
    if whole then return whole, true, false end

    if builtVersion ~= addonTable.dictVersion then Build() end

    local changed = false
    -- Un enlace con el nombre cambiado no se puede enviar.
    local links = {}
    local original = text
    text = addonTable.HideLinks(text, links)
    text = string_gsub(text, "\194[\161\191]", "") -- ¡ y ¿: sobran en inglés, y WORD los pega a la palabra
    local textLower = string_lower(text)
    local seen = {}
    local english = {} -- palabras inglesas que ya ha puesto el paso de frases

    for word in string_gmatch(textLower, WORD) do
        local bucket = ReverseByFirst[word]
        if bucket and not seen[word] then
            seen[word] = true
            for _, phrase in ipairs(bucket) do
                if string_find(textLower, phrase, 1, true) then
                    local source = ReverseDict[phrase]
                    local replaced
                    text, replaced = string_gsub(text, addonTable.CaseInsensitivePattern(phrase),
                        function() return source end)
                    if replaced > 0 then
                        changed = true
                        textLower = string_lower(text)
                        for w in string_gmatch(string_lower(source), WORD) do english[w] = true end
                    end
                end
            end
        end
    end

    local partial = false
    text = string_gsub(text, "(" .. WORD .. ")", function(word)
        local lower = string_lower(word)
        local source = ReverseDict[lower]
        if not source then
            -- La jerga ya escrita en inglés ("icc") y los números valen como están.
            if not (english[lower] or MasterDict[lower] or string_find(word, "%d")) then partial = true end
            return word
        end
        changed = true
        return source
    end)

    if not changed then return original, false, partial end
    return addonTable.RestoreLinks(text, links), true, partial
end

-- ==========================================
-- SUGERENCIAS AL ESCRIBIR (Modules/Autocomplete.lua)
-- ==========================================
-- ";gra" en la caja del chat: términos y frases del idioma destino que casan con
-- la consulta, cada uno con lo que se escribe en inglés. Las frases salen de
-- Data/Plantillas (las que no tienen huecos) y los términos del índice inverso.


local Suggestions = {}
local suggestVersion, suggestLocale

local function BuildSuggestions(target)
    if builtVersion ~= addonTable.dictVersion then Build() end
    wipe(Suggestions)
    local seen = {}
    local function add(text, out)
        local key = Fold(text)
        if text == "" or seen[key] then return end
        seen[key] = true
        Suggestions[#Suggestions + 1] = { text = text, out = out, key = key }
    end

    -- Frases primero: a igualdad de texto gana la frase sobre la palabra suelta.
    EachPhrase(add)

    local words = {}
    for key in pairs(ReverseDict) do words[#words + 1] = key end
    table_sort(words)
    for _, key in ipairs(words) do add(ReverseText[key] or key, ReverseDict[key]) end

    suggestVersion, suggestLocale = addonTable.dictVersion, target
end

-- Consulta bajo el cursor: ";" al principio o tras un espacio, y al menos una
-- letra detrás. Devuelve la consulta y la posición del ";" (desde 1).
function addonTable.SuggestQuery(text, cursor)
    local before = string_sub(text, 1, cursor)
    local at, query = string_match(before, "();([^;]+)$")
    if not at or string_find(query, "^%s") then return end
    if at > 1 and not string_find(string_sub(before, at - 1, at - 1), "^%s$") then return end
    return query, at
end

-- Mejor primero: empieza por la consulta, luego una palabra que empieza por
-- ella, luego la contiene; a igualdad, el texto más corto.
function addonTable.SuggestMatches(query, max)
    local target = WoWTranslatorDB.targetLocale or "esES"
    if suggestVersion ~= addonTable.dictVersion or suggestLocale ~= target then BuildSuggestions(target) end
    query = Fold(query)
    local found = {}
    for _, e in ipairs(Suggestions) do
        local at = string_find(e.key, query, 1, true)
        if at then
            local score = at == 1 and 1 or (string_sub(e.key, at - 1, at - 1) == " " and 2 or 3)
            found[#found + 1] = { e = e, score = score }
        end
    end
    table_sort(found, function(a, b)
        if a.score ~= b.score then return a.score < b.score end
        if #a.e.key ~= #b.e.key then return #a.e.key < #b.e.key end
        return a.e.key < b.e.key
    end)
    local out = {}
    for i = 1, math.min(#found, max or 40) do out[i] = found[i].e end
    return out
end
