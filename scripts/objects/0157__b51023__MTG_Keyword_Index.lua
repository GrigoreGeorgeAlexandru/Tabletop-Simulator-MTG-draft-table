--[[--
    MTG Keyword Board - Tactile Edition (Button Version)

    Changes:
    - Uses object buttons instead of Object UI.
    - Text is attached directly to the spawned flashcard.
    - Buttons can be hidden by hiding the object.
    - Automatic word wrapping.
]]

--------------------------------------------------
-- Utility Functions
--------------------------------------------------

function escapeXml(s)
    if not s then return "" end
    s = string.gsub(s, "&", "&amp;")
    s = string.gsub(s, "<", "&lt;")
    s = string.gsub(s, ">", "&gt;")
    s = string.gsub(s, '"', "&quot;")
    s = string.gsub(s, "'", "&apos;")
    return s
end

function wrapText(text, lineLength)
    if text == nil then return "" end

    local result = ""
    local line = ""

    for word in text:gmatch("%S+") do
        if #line + #word + 1 > lineLength then
            result = result .. line .. "\n"
            line = word
        else
            if line == "" then
                line = word
            else
                line = line .. " " .. word
            end
        end
    end

    return result .. line
end

--------------------------------------------------
-- KEYWORD DATA
--------------------------------------------------


-- 1. DATA: The Complete Database
local keywordData = {
    { name = "Abandon", reminder = "Abandon (Turn a scheme card face down and put it on the bottom of its owner's scheme deck.)", beginner = "End the current scheme in Archenemy format.", desc = "Turn a scheme face down and put it on the bottom of its owner's scheme deck." },
    { name = "Absorb", reminder = "If a source would deal damage to this creature, prevent N of that damage.", beginner = "This creature takes N less damage from everything that would damage it.", desc = "If a source would deal damage to this, prevent N of that damage." },
    { name = "Acorn", reminder = "Cards with the acorn security stamp are not legal for constructed play.", beginner = "These cards are for casual/un-set games only, not tournament legal.", desc = "Counter used for external visits/stickers (Un-sets). Has no inherent rules effect." },
    { name = "Activate", reminder = "To activate an activated ability, pay its costs and put it on the stack.", beginner = "Pay the cost shown before the colon to use the ability after it.", desc = "To pay the cost of an activated ability and put it on the stack." },
    { name = "Adamant", reminder = "Adamant — This spell has additional or different effects if three mana of the same color was spent to cast it.", beginner = "Get a bonus if you used three or more mana of the same color to cast this spell.", desc = "Ability word. Effect active if you spent three mana of the same color to cast this spell." },
    { name = "Adapt", reminder = "If this creature has no +1/+1 counters on it, put N +1/+1 counters on it.", beginner = "Pay the cost to make this creature permanently bigger, but only works once.", desc = "{Cost}: If this has no +1/+1 counters, put N +1/+1 counters on it." },
    { name = "Addendum", reminder = "Addendum — This spell has an additional effect if you cast it during your main phase.", beginner = "Cast this during your main phase (not on your opponent's turn) to get an extra bonus.", desc = "Ability word. Bonus effect if you cast this spell during your main phase." },
    { name = "Adventure", reminder = "You may cast this card as an Adventure spell. Exile it, then you may cast the creature from exile.", beginner = "Choose to cast either the small spell first (then the creature later) or just cast the creature normally.", desc = "Cast as Adventure spell (exile it). Cast creature later from exile." },
    { name = "Affinity", reminder = "Affinity for [text] (This spell costs {1} less to cast for each [text] you control.)", beginner = "This costs less to cast based on how many of the specified permanents you have.", desc = "Cost to cast is reduced by 1 for each permanent of the specified type you control." },
    { name = "Afflict", reminder = "Afflict N (Whenever this creature becomes blocked, defending player loses N life.)", beginner = "Even if this creature is blocked, the blocking player still loses life.", desc = "Whenever this creature becomes blocked, defending player loses N life." },
    { name = "Afterlife", reminder = "Afterlife N (When this creature dies, create N 1/1 white and black Spirit creature tokens with flying.)", beginner = "When this creature dies, you get flying Spirit tokens as compensation.", desc = "When this dies, create N 1/1 white and black Spirit creature tokens with flying." },
    { name = "Aftermath", reminder = "Aftermath (Cast this spell only from your graveyard. Then exile it.)", beginner = "The right half of this split card can only be cast from your graveyard after the first half resolves.", desc = "Cast this half from your graveyard. Then exile it." },
    { name = "Airbend", reminder = "Airbend — Exile target [permanent/spell]. For as long as it remains exiled, its owner may cast it by paying [cost].", beginner = "Temporarily remove something from the game, but the owner can bring it back by paying a cost.", desc = "Exile a permanent or spell. Its owner can cast it later for a specific cost." },
    { name = "Alliance", reminder = "Alliance — Whenever another creature enters the battlefield under your control, [effect].", beginner = "This triggers every time you play or create another creature.", desc = "Ability word. Trigger whenever another creature enters the battlefield under your control." },
    { name = "Amass", reminder = "Amass [Subtype] N (Put N +1/+1 counters on an Army you control. It's also a [Subtype]. If you don't control an Army, create a 0/0 black [Subtype] Army creature token first.)", beginner = "Build up your Army token by adding +1/+1 counters, or create one if you don't have one yet.", desc = "Put +1/+1 counters on an Army you control. If none, create a 0/0 Zombie Army first." },
    { name = "Amplify", reminder = "Amplify N (As this enters the battlefield, reveal any number of cards from your hand that share a creature type with it. This creature enters the battlefield with N +1/+1 counters on it for each card revealed this way.)", beginner = "Reveal matching creature types from your hand when this enters to make it start bigger.", desc = "As this enters, reveal cards of same type from hand. Get +1/+1 counters for each." },
    { name = "Annihilator", reminder = "Annihilator N (Whenever this creature attacks, defending player sacrifices N permanents.)", beginner = "When this attacks, your opponent must sacrifice permanents before declaring blockers.", desc = "Whenever this attacks, defending player sacrifices N permanents." },
    { name = "Ante", reminder = "Before the game begins, each player puts a card from their deck into the ante zone. The winner of the game takes all cards in the ante zone.", beginner = "An obsolete mechanic where players bet cards from their deck - winner takes all (not legal in any format).", desc = "(Obsolete) Before the game, each player puts a card from their deck into the ante zone. Winner takes all ante cards." },
    { name = "Artifact Landwalk", reminder = "Artifact landwalk (This creature can't be blocked as long as defending player controls an artifact land.)", beginner = "This creature can't be blocked if your opponent has an artifact land.", desc = "This creature is unblockable if defending player controls an Artifact Land." },
    { name = "Ascend", reminder = "Ascend (If you control ten or more permanents, you get the city's blessing for the rest of the game.)", beginner = "Once you have 10 permanents, you permanently unlock the city's blessing for various bonuses.", desc = "If you control ten or more permanents, you get the city's blessing for the rest of the game." },
    { name = "Assemble", reminder = "Assemble (Put a Contraption card from your Contraption deck face up onto one of your sprockets.)", beginner = "Put a Contraption from your special deck onto the battlefield on one of your three sprockets.", desc = "Put a Contraption onto the battlefield on a sprocket." },
    { name = "Assist", reminder = "Assist (Another player can pay up to [cost] of this spell's cost.)", beginner = "An opponent or teammate can help pay for this spell if they want to.", desc = "Another player can pay up to N of this spell's generic mana cost." },
    { name = "Attach", reminder = "To attach an Equipment, Aura, or Fortification to a permanent.", beginner = "Put the Equipment, Aura, or Fortification onto a permanent it can legally attach to.", desc = "To equip Equipment, enchant with Aura, or fortify with Fortification to a permanent." },
    { name = "Aura", reminder = "Enchant [quality] (Target a [quality] as you cast this. This card enters the battlefield attached to that permanent.)", beginner = "An enchantment that attaches to something specific - if that thing leaves play, the Aura goes to the graveyard.", desc = "Enchantment subtype. Attached to a permanent. If the permanent leaves, Aura goes to graveyard." },
    { name = "Aura Swap", reminder = "Aura swap [cost] ([Cost]: Exchange this Aura with an Aura card in your hand.)", beginner = "Pay the cost to trade this Aura for a different Aura from your hand.", desc = "{Cost}: Exchange this Aura with an Aura card in your hand." },
    { name = "Awaken", reminder = "Awaken N—[cost] (If you cast this spell for [cost], also put N +1/+1 counters on target land you control and it becomes a 0/0 Elemental creature with haste. It's still a land.)", beginner = "Pay extra to also turn one of your lands into a creature with +1/+1 counters.", desc = "Put N +1/+1 counters on target land you control. It becomes a 0/0 Elemental creature with haste." },
    { name = "Background", reminder = "This enchantment can be your commander along with a legendary creature with 'Choose a Background.'", beginner = "In Commander, this can be your second commander if your main commander has 'Choose a Background.'", desc = "Enchantment type that can be chosen as a Background for specific commanders. Works with 'Choose a Background.'" },
    { name = "Backup", reminder = "Backup N (When this creature enters the battlefield, put N +1/+1 counters on target creature. If that's another creature, it gains the following abilities until end of turn.)", beginner = "When this enters, boost another creature and temporarily give it this creature's abilities.", desc = "Enters with N +1/+1 counters on target. If that's another creature, it gains this creature's abilities." },
    { name = "Banding", reminder = "Banding (Any creatures with banding, and up to one without, can attack in a band. Bands are blocked as a group. If any creatures with banding you control are blocking or being blocked by a creature, you divide that creature's combat damage, not its controller, among any of the creatures it's being blocked by or is blocking.)", beginner = "Attack or block as a group and you decide how combat damage is divided among them.", desc = "Creatures attack/block in a band. You choose how combat damage is assigned to them." },
    { name = "Bargain", reminder = "Bargain (You may sacrifice an artifact, enchantment, or token as you cast this spell.)", beginner = "You can sacrifice an artifact, enchantment, or token when casting this for an additional effect.", desc = "You may sacrifice an artifact, enchantment, or token as an additional cost." },
    { name = "Battalion", reminder = "Battalion — Whenever this creature and at least two other creatures attack, [effect].", beginner = "Attack with this and at least two other creatures to trigger the bonus effect.", desc = "Trigger when this and at least two other creatures attack." },
    { name = "Battle Cry", reminder = "Battle cry (Whenever this creature attacks, each other attacking creature gets +1/+0 until end of turn.)", beginner = "When this attacks, all your other attacking creatures get a temporary power boost.", desc = "Whenever this creature attacks, each other attacking creature gets +1/+0 until end of turn." },
    { name = "Behold", reminder = "Behold [quality] — [Effect] if you control a permanent with [quality] or reveal a card with [quality] from your hand.", beginner = "Get a bonus if you control or reveal a card with the specified quality.", desc = "Condition met if you control a permanent of the specified type or reveal one from your hand." },
    { name = "Bestow", reminder = "Bestow [cost] (If you cast this card for its bestow cost, it's an Aura spell with enchant creature. It becomes a creature again if it's not attached to a creature.)", beginner = "Choose to cast this as a creature or pay the bestow cost to attach it to another creature as an Aura.", desc = "Cast as creature or Aura. If cast as Aura, it becomes a creature again if it's not attached." },
    { name = "Blight", reminder = "Blight N (Put N -1/-1 counters on target creature you control.)", beginner = "Put -1/-1 counters on your own creature as a cost for a powerful effect.", desc = "Put N -1/-1 counters on a creature you control." },
    { name = "Blitz", reminder = "Blitz [cost] (If you cast this spell for its blitz cost, it gains haste and \"When this creature dies, draw a card.\" Sacrifice it at the beginning of the next end step.)", beginner = "Pay the blitz cost to get this creature immediately with haste, then sacrifice it and draw a card at end of turn.", desc = "Cast for Blitz cost. It gains haste and 'When this dies, draw a card'. Sacrifice it at end step." },
    { name = "Blood", reminder = "Blood tokens are artifact tokens with \"{1}, {T}, Discard a card, Sacrifice this artifact: Draw a card.\"", beginner = "A token you can sacrifice to discard a card and draw a new one.", desc = "Artifact Token. {1}, {T}, Discard a card, Sacrifice this: Draw a card." },
    { name = "Bloodrush", reminder = "Bloodrush — [Cost], Discard this card: Target attacking creature gets [bonus] until end of turn.", beginner = "Instead of casting this creature, discard it to pump up an attacking creature.", desc = "{Cost}, Discard: Target attacking creature gets stats/abilities." },
    { name = "Bloodthirst", reminder = "Bloodthirst N (If an opponent was dealt damage this turn, this creature enters the battlefield with N +1/+1 counters on it.)", beginner = "If you damaged an opponent this turn, this creature enters with +1/+1 counters.", desc = "If an opponent was dealt damage this turn, this enters with N +1/+1 counters." },
    { name = "Boast", reminder = "Boast — [Cost]: [Effect]. (Activate only if this creature attacked this turn and only once each turn.)", beginner = "After this creature attacks, you can activate this ability once.", desc = "Activate this ability only if this creature attacked this turn and only once each turn." },
    { name = "Bolster", reminder = "Bolster N (Choose a creature with the least toughness among creatures you control and put N +1/+1 counters on it.)", beginner = "Put +1/+1 counters on your weakest creature.", desc = "Choose creature with least toughness. Put N +1/+1 counters on it." },
    { name = "Burrowing", reminder = "Burrowing (This creature can't be blocked by creatures with flying.)", beginner = "Flying creatures can't block this ground-based creature.", desc = "Can't be blocked by creatures with flying." },
    { name = "Bury", reminder = "(Obsolete) Put the permanent into its owner's graveyard. It can't be regenerated.", beginner = "An old term meaning destroy with no regeneration - no longer used in modern Magic.", desc = "(Obsolete) Put the card into the graveyard. Cannot be regenerated. Now replaced by 'destroy' or 'sacrifice'." },
    { name = "Bushido", reminder = "Bushido N (Whenever this creature blocks or becomes blocked, it gets +N/+N until end of turn.)", beginner = "This creature gets bigger whenever it enters combat.", desc = "When this blocks or becomes blocked, it gets +N/+N until end of turn." },
    { name = "Buyback", reminder = "Buyback [cost] (You may pay an additional [cost] as you cast this spell. If the buyback cost was paid, put this spell into its owner's hand instead of into that player's graveyard as it resolves.)", beginner = "Pay extra when casting to get the spell back to your hand instead of the graveyard.", desc = "You may pay additional cost as you cast this. If you do, return it to hand as it resolves." },
    { name = "Cascade", reminder = "Cascade (When you cast this spell, exile cards from the top of your library until you exile a nonland card that costs less. You may cast it without paying its mana cost. Put the exiled cards on the bottom of your library in a random order.)", beginner = "When you cast this, flip cards off your library until you find a cheaper spell you can cast for free.", desc = "Exile top cards until nonland with less MV. Cast it without paying mana cost. Put rest on bottom." },
    { name = "Cast", reminder = "To cast a spell, take it from where it is (usually your hand), pay its costs, and put it on the stack.", beginner = "The act of playing a spell by paying its mana cost and putting it on the stack.", desc = "Take a spell from your hand (usually), pay costs, and put it on the stack." },
    { name = "Casualty", reminder = "Casualty N (As you cast this spell, you may sacrifice a creature with power N or greater. When you do, copy this spell.)", beginner = "Sacrifice a big enough creature when casting to copy the spell.", desc = "As additional cost, sacrifice a creature with power N or greater to copy this spell." },
    { name = "Celebration", reminder = "Celebration — [Effect] if two or more nonland permanents entered the battlefield under your control this turn.", beginner = "Get a bonus if you've played or created at least two nonland permanents this turn.", desc = "Effect active if two or more nonland permanents entered under your control this turn." },
    { name = "Champion", reminder = "Champion a [quality] (When this enters the battlefield, sacrifice it unless you exile another [quality] you control. When this leaves the battlefield, that card returns to the battlefield.)", beginner = "Temporarily exile one of your creatures to keep this, then get it back when this leaves.", desc = "When this enters, sacrifice it unless you exile another permanent of [type]. Return that card when this leaves." },
    { name = "Changeling", reminder = "Changeling (This card is every creature type.)", beginner = "This creature counts as every creature type at once for tribal synergies.", desc = "This card is every creature type." },
    { name = "Channel", reminder = "Channel — [Cost], Discard this card: [Effect].", beginner = "Instead of casting this, discard it from your hand to activate a special ability.", desc = "{Cost}, Discard: Activate ability. (Kamigawa)." },
    { name = "Chroma", reminder = "Chroma — [Effect] for each mana symbol of [color] in the mana costs of permanents you control.", beginner = "Count specific colored mana symbols on your permanents for a scaling effect.", desc = "Effect based on number of specific mana symbols in costs of cards you control." },
    { name = "Cipher", reminder = "Cipher (Then you may exile this spell card encoded on a creature you control. Whenever that creature deals combat damage to a player, its controller may cast a copy of the encoded card without paying its mana cost.)", beginner = "After casting, exile this on a creature - when it deals combat damage, cast a copy for free.", desc = "Exile on a creature after casting. When that creature deals combat damage, cast a copy for free." },
    { name = "Clash", reminder = "Clash (Each clashing player reveals the top card of their library, then puts that card on the top or bottom. A player wins if their card had a higher mana value.)", beginner = "Both players reveal top cards - highest mana value wins.", desc = "Each player reveals top card. Winner is whoever reveals highest mana value." },
    { name = "Cleave", reminder = "Cleave [cost] (You may cast this spell for its cleave cost. If you do, remove the words in square brackets.)", beginner = "Pay extra to remove the bracketed text, making the spell stronger.", desc = "You may cast this spell for its Cleave cost. If you do, remove the bracketed text." },
    { name = "Cloak", reminder = "Cloak (Put the top card of your library onto the battlefield face down as a 2/2 creature with ward {2}. Turn it face up any time for its mana cost if it's a creature card.)", beginner = "Manifest your top card as a protected 2/2 that can be flipped up later.", desc = "Manifest top card, but it has Ward 2. Turn face up anytime for mana cost." },
    { name = "Clue", reminder = "Clue tokens have '{2}, {T}, Sacrifice this artifact: Draw a card.'", beginner = "An artifact token you can sacrifice to pay 2 mana and draw a card.", desc = "Artifact Token. {2}, Sacrifice this: Draw a card." },
    { name = "Cohort", reminder = "Cohort — Tap this creature and another untapped Ally you control: [Effect].", beginner = "Tap this and another Ally together to activate the ability.", desc = "Ability word. Tap this creature and an untapped Ally you control to activate an ability." },
    { name = "Collect Evidence", reminder = "Collect evidence N (Exile cards with total mana value N or greater from your graveyard.)", beginner = "Exile cards from your graveyard that add up to N or more mana value.", desc = "Exile cards from your graveyard with total mana value N or greater." },
    { name = "Command", reminder = "Command (Choose two or more modes, as specified on the card.)", beginner = "Modal spells that let you choose multiple effects.", desc = "Choose multiple modes for a spell." },
    { name = "Commit A Crime", reminder = "Commit a crime (Target an opponent, anything an opponent controls, or a card in an opponent's graveyard.)", beginner = "Targeting any of your opponent's stuff counts as committing a crime.", desc = "Target opponent, a spell/ability they control, or card in their graveyard." },
    { name = "Companion", reminder = "Companion — [Condition] (If this card is your chosen companion, you may put it into your hand from outside the game for {3} as a sorcery.)", beginner = "If your deck meets the requirement, start with this in your sideboard and pay 3 to put it in hand.", desc = "If deck meets condition, reveal from sideboard. Pay {3} to put into hand." },
    { name = "Compleated", reminder = "Compleated ([Phyrexian mana symbol] can be paid with either colored mana or 2 life. If life was paid, this planeswalker enters with two fewer loyalty counters.)", beginner = "Pay life instead of colored mana, but the planeswalker enters with 2 fewer loyalty.", desc = "Pay 2 life for Phyrexian mana. If you do, enters with two fewer loyalty counters." },
    { name = "Connive", reminder = "Connive (Draw a card, then discard a card. If you discarded a nonland card, put a +1/+1 counter on this creature.)", beginner = "Draw then discard - if you discarded a nonland, get a +1/+1 counter.", desc = "Draw, then discard. If nonland discarded, put +1/+1 counter on this creature." },
    { name = "Conspire", reminder = "Conspire (As you cast this spell, you may tap two untapped creatures you control that share a color with it. When you do, copy it.)", beginner = "Tap two creatures that share a color with this spell to copy it.", desc = "Tap two untapped creatures you control that share a color with this spell to copy it." },
    { name = "Constellation", reminder = "Constellation — Whenever an enchantment enters the battlefield under your control, [effect].", beginner = "Triggers when you play an enchantment.", desc = "Trigger whenever an enchantment enters the battlefield under your control." },
    { name = "Converge", reminder = "Converge — [Effect] for each color of mana spent to cast this spell.", beginner = "Gets stronger based on how many different colors of mana you used to cast it.", desc = "Ability word. Effect scales based on the number of colors of mana spent to cast this spell." },
    { name = "Convert", reminder = "Convert (Turn a Transformers double-faced card to its other face.)", beginner = "Transform for Transformers cards - flip to the other side.", desc = "Transform a Transformers double-faced card." },
    { name = "Convoke", reminder = "Convoke (Your creatures can help cast this spell. Each creature you tap while casting this spell pays for {1} or one mana of that creature's color.)", beginner = "Tap your creatures to help pay for this spell - each one counts as one mana.", desc = "Your creatures can help cast this spell. Each creature taps for 1 mana of its color or generic." },
    { name = "Corrupted", reminder = "Corrupted — [Effect] as long as an opponent has three or more poison counters.", beginner = "This ability is active if any opponent has 3 or more poison counters.", desc = "Abilities active if an opponent has three or more poison counters." },
    { name = "Council's Dilemma", reminder = "Council's dilemma — Starting with you, each player votes for [option A] or [option B].", beginner = "Everyone votes between two options, and the effect changes based on the vote totals.", desc = "Ability word. Each player votes for one of two options. Effect scales based on votes." },
    { name = "Counter (noun)", reminder = "A marker placed on an object or player.", beginner = "A physical marker (like a die or bead) placed on cards or players to track various effects.", desc = "A marker placed on an object (e.g., +1/+1, charge, loyalty)." },
    { name = "Counter (verb)", reminder = "To counter a spell or ability means to cancel it and remove it from the stack.", beginner = "Cancel a spell or ability so it doesn't resolve and has no effect.", desc = "Cancel a spell or ability so it has no effect. Remove it from the stack." },
    { name = "Coven", reminder = "Coven — [Effect] if you control three or more creatures with different powers.", beginner = "Active when you control three or more creatures that each have different power values.", desc = "Ability word. Trigger when you control three or more creatures with different powers." },
    { name = "Craft With...", reminder = "Craft with [materials] [cost] (Exile this artifact, exile [materials] from among permanents you control and/or cards in your graveyard: Return this card transformed under its owner's control. Craft only as a sorcery.)", beginner = "Exile this and other specified materials to flip it into a more powerful transformed version.", desc = "Exile specified materials from play/grave to return this card transformed." },
    { name = "Create", reminder = "To create a token, put it onto the battlefield.", beginner = "Make a token and put it onto the battlefield.", desc = "Put a token onto the battlefield." },
    { name = "Crew", reminder = "Crew N (Tap any number of creatures you control with total power N or more: This Vehicle becomes an artifact creature until end of turn.)", beginner = "Tap creatures with enough total power to turn this Vehicle into a creature for the turn.", desc = "Tap any number of creatures with total power N or more: This Vehicle becomes an artifact creature." },
    { name = "Cumulative Upkeep", reminder = "Cumulative upkeep [cost] (At the beginning of your upkeep, put an age counter on this permanent, then sacrifice it unless you pay its upkeep cost for each age counter on it.)", beginner = "Each turn, pay an increasing cost (once for each age counter) or sacrifice this permanent.", desc = "At beginning of upkeep, put an age counter on this, then sacrifice unless you pay cost for each counter." },
    { name = "Cycling", reminder = "Cycling [cost] (Discard this card: Draw a card.)", beginner = "Discard this card to draw another card.", desc = "{Cost}, Discard this card: Draw a card." },
    { name = "Dash", reminder = "Dash [cost] (You may cast this spell for its dash cost. It gains haste and returns to your hand at the beginning of your end step.)", beginner = "Pay the dash cost to cast this creature with haste, then it returns to your hand at end of turn.", desc = "Cast for Dash cost. It gains haste and returns to hand at beginning of end step." },
    { name = "Daunt", reminder = "Daunt (This creature can't be blocked by creatures with power 2 or less.)", beginner = "Creatures with 2 or less power can't block this.", desc = "Can't be blocked by creatures with power 2 or less." },
    { name = "Daybound", reminder = "Daybound (If a player casts no spells during their own turn, it becomes night next turn.)", beginner = "If it becomes night, this transforms to its nightbound side.", desc = "If it is night and this permanent is represented by a transforming card, it enters transformed. As it becomes night, if this permanent is front face up, transform it." },
    { name = "Daybound / Nightbound", reminder = "If a player casts no spells during their turn, it becomes night. If a player casts two or more spells during their turn, it becomes day.", beginner = "Day/night changes based on spell count - affects when daybound/nightbound cards transform.", desc = "Permanents transform based on whether a player cast no spells (Night) or two spells (Day) last turn." },
    { name = "Deathtouch", reminder = "Deathtouch (Any amount of damage this deals to a creature is enough to destroy it.)", beginner = "Even just 1 damage from this creature will destroy any creature it damages.", desc = "Any amount of damage this deals to a creature is enough to destroy it." },
    { name = "Decayed", reminder = "Decayed (This creature can't block. When it attacks, sacrifice it at end of combat.)", beginner = "This creature can only attack once before being sacrificed, and it can't block.", desc = "This creature can't block. When it attacks, sacrifice it at end of combat." },
    { name = "Defender", reminder = "Defender (This creature can't attack.)", beginner = "This creature can only block, it cannot attack.", desc = "This creature cannot attack." },
    { name = "Delirium", reminder = "Delirium — [Effect] if there are four or more card types among cards in your graveyard.", beginner = "Active when your graveyard has 4+ different card types (like creature, instant, land, artifact).", desc = "Effect active if you have 4+ card types in your graveyard." },
    { name = "Delve", reminder = "Delve (Each card you exile from your graveyard while casting this spell pays for {1}.)", beginner = "Exile cards from your graveyard to reduce the generic mana cost.", desc = "Each card you exile from your graveyard while casting this spell pays for {1}." },
    { name = "Demonstrate", reminder = "Demonstrate (When you cast this spell, you may copy it. If you do, choose an opponent to also copy it. They may choose new targets for their copy.)", beginner = "Copy this spell - if you do, an opponent also gets to copy it.", desc = "When you cast, you may copy it. If you do, an opponent copies it too." },
    { name = "Descend", reminder = "Descend (You descended this turn if a permanent card was put into your graveyard from anywhere.)", beginner = "Active if a permanent went to your graveyard from anywhere this turn.", desc = "You descended if a permanent card was put into your graveyard from anywhere." },
    { name = "Destroy", reminder = "Destroy (Move a permanent from the battlefield to its owner's graveyard.)", beginner = "Remove a permanent from play by putting it in the graveyard.", desc = "Move permanent from battlefield to graveyard." },
    { name = "Detain", reminder = "Detain (Until your next turn, that permanent can't attack or block and its activated abilities can't be activated.)", beginner = "Locks down a permanent until your next turn.", desc = "Target permanent can't attack, block, or activate abilities until your next turn." },
    { name = "Dethrone", reminder = "Dethrone (Whenever this creature attacks the player with the most life or tied for most life, put a +1/+1 counter on it.)", beginner = "Gets a +1/+1 counter when attacking the life leader.", desc = "Whenever this creature attacks the player with the most life, put a +1/+1 counter on it." },
    { name = "Devoid", reminder = "Devoid (This card has no color.)", beginner = "This card is colorless even if it has colored mana symbols.", desc = "This card has no color." },
    { name = "Devotion", reminder = "Devotion to [color] — Count each mana symbol in the mana costs of permanents you control.", beginner = "Count colored mana symbols on your permanents.", desc = "Count mana symbols of a certain color among permanents you control." },
    { name = "Devour", reminder = "Devour N (As this enters the battlefield, you may sacrifice any number of creatures. This creature enters the battlefield with N +1/+1 counters on it for each of those creatures.)", beginner = "Sacrifice creatures as this enters to make it bigger.", desc = "As this enters, sacrifice any number of creatures. Gets N +1/+1 counters for each." },
    { name = "Disappear", reminder = "Disappear — [Effect] if a permanent left the battlefield under your control this turn.", beginner = "Triggers at end of turn if any of your permanents left play this turn (like Revolt, renamed for the TMNT set).", desc = "Ability word. Trigger at end of turn if a permanent you controlled left the battlefield this turn. (Introduced in Teenage Mutant Ninja Turtles 2026; functionally identical to Revolt.)" },
    { name = "Discard", reminder = "Discard (Put a card from your hand into your graveyard.)", beginner = "Move a card from your hand to the graveyard.", desc = "Take card from hand and put into graveyard." },
    { name = "Discover", reminder = "Discover N (Exile cards from the top of your library until you exile a nonland card with mana value N or less. Cast it without paying its mana cost or put it into your hand. Put the rest on the bottom in a random order.)", beginner = "Reveal cards until you find one with low enough cost, then cast it free or put it in hand.", desc = "Exile top cards until you find nonland with MV N or less. Cast free or put in hand." },
    { name = "Disguise", reminder = "Disguise [cost] (You may cast this card face down for {3} as a 2/2 creature with ward {2}. Turn it face up any time for its disguise cost.)", beginner = "Play this face-down as a protected 2/2 creature for 3 mana, then flip it up later by paying its disguise cost.", desc = "Cast face down as 2/2 with Ward 2 for {3}. Turn face up for disguise cost." },
    { name = "Disturb", reminder = "Disturb [cost] (You may cast this card from your graveyard transformed for its disturb cost.)", beginner = "Cast this from your graveyard as its transformed back side by paying the disturb cost.", desc = "Cast this card from your graveyard transformed for its disturb cost." },
    { name = "Domain", reminder = "Domain — [Effect] for each basic land type among lands you control.", beginner = "The more different basic land types you control (Plains, Island, Swamp, Mountain, Forest), the stronger the effect.", desc = "Effect based on the number of basic land types you control." },
    { name = "Double", reminder = "To double a quantity, multiply it by two.", beginner = "Multiply the specified quantity (tokens, counters, life, etc.) by two.", desc = "Multiply a quantity (tokens, counters, life) by two." },
    { name = "Double Strike", reminder = "Double strike (This creature deals both first-strike and regular combat damage.)", beginner = "Deals combat damage twice - once with first strike and once normally.", desc = "Deals both first-strike and regular combat damage." },
    { name = "Dredge", reminder = "Dredge N (If you would draw a card, you may mill N cards instead. If you do, return this card from your graveyard to your hand.)", beginner = "Instead of drawing, mill cards and return this from your graveyard to hand.", desc = "If you would draw, you may mill N cards and return this card from graveyard to hand instead." },
    { name = "Earthbend", reminder = "Earthbend — Target land becomes a 0/0 creature with haste and counters. It's still a land. When it leaves the battlefield, return it to the battlefield tapped.", beginner = "Turn a land into a creature temporarily - comes back as a land when it leaves.", desc = "Target land becomes a 0/0 creature with haste and counters. Returns tapped if it leaves." },
    { name = "Echo", reminder = "Echo [cost] (At the beginning of your upkeep, if this came under your control since the beginning of your last upkeep, sacrifice it unless you pay its echo cost.)", beginner = "Pay again next turn or sacrifice it.", desc = "At the beginning of your next upkeep, sacrifice this unless you pay its echo cost." },
    { name = "Eerie", reminder = "Eerie — Whenever an enchantment enters the battlefield under your control or you fully unlock a Room, [effect].", beginner = "Triggers when you play enchantments or fully unlock Rooms.", desc = "Trigger whenever an enchantment enters or you unlock a Room." },
    { name = "Embalm", reminder = "Embalm [cost] ([Cost], Exile this card from your graveyard: Create a token that's a copy of it, except it's a white Zombie in addition to its other types with no mana cost. Embalm only as a sorcery.)", beginner = "Exile this from your graveyard to create a white Zombie token copy.", desc = "{Cost}, Exile from graveyard: Create a token copy (white Zombie). Sorcery speed." },
    { name = "Emerge", reminder = "Emerge [cost] (You may cast this spell by sacrificing a creature and paying the emerge cost reduced by that creature's mana value.)", beginner = "Sacrifice a creature to cast this cheaper - reduce cost by that creature's mana value.", desc = "You may cast this spell by sacrificing a creature and paying difference in mana costs." },
    { name = "Eminence", reminder = "Eminence — [Effect] (This ability works from the command zone or the battlefield.)", beginner = "Commander ability that works even when it's in the command zone.", desc = "Commander ability active from the command zone or battlefield." },
    { name = "Enchant", reminder = "Enchant [quality] (Target a [quality] as you cast this. This card enters the battlefield attached to that [quality].)", beginner = "Specifies what this Aura can be attached to when you cast it.", desc = "Indicates what an Aura can be attached to (e.g., 'Enchant creature')." },
    { name = "Encore", reminder = "Encore [cost] ([Cost], Exile this card from your graveyard: For each opponent, create a token copy that attacks that opponent this turn if able. They gain haste. Sacrifice them at the beginning of the next end step. Activate only as a sorcery.)", beginner = "Exile this from graveyard to create copies that attack each opponent, then get sacrificed.", desc = "{Cost}, Exile from graveyard: Create token copy for each opponent. Attack them. Sacrifice at end." },
    { name = "Endures", reminder = "Endures is a custom ability. See the specific card for details.", beginner = "A custom mechanic - check the individual card for what it does.", desc = "Custom Ability. See card for details." },
    { name = "Energy", reminder = "Energy counters are a counter type on players, represented by {E}. You can spend energy counters to pay costs.", beginner = "Counters on you that can be spent to activate abilities.", desc = "Counter on player ({E}). Spend them to pay for costs of abilities." },
    { name = "Enlist", reminder = "Enlist (As this creature attacks, you may tap a nonattacking creature you control without summoning sickness. When you do, add its power to this creature's until end of turn.)", beginner = "Tap a non-attacking creature to boost this attacker's power.", desc = "Tap a nonattacking creature to add its power to this attacking creature until end of turn." },
    { name = "Enrage", reminder = "Enrage — Whenever this creature is dealt damage, [effect].", beginner = "Triggers when this creature takes any damage.", desc = "Trigger whenever this creature is dealt damage." },
    { name = "Entwine", reminder = "Entwine [cost] (Choose both if you pay the entwine cost.)", beginner = "Pay extra to get both modes instead of choosing one.", desc = "Choose both modes if you pay the entwine cost." },
    { name = "Epic", reminder = "Epic (For the rest of the game, you can't cast spells. At the beginning of each of your upkeeps, copy this spell except for its epic ability.)", beginner = "Cast this once and it copies itself every turn, but you can't cast any other spells.", desc = "Cast this spell. You can't cast spells for rest of game. Copy this at each upkeep." },
    { name = "Equip", reminder = "Equip [cost] ([Cost]: Attach to target creature you control. Equip only as a sorcery.)", beginner = "Pay to attach this Equipment to one of your creatures.", desc = "{Cost}: Attach to target creature you control. Sorcery speed." },
    { name = "Equipment", reminder = "Equipment is an artifact subtype. Equipment can be attached to creatures using the equip ability and remains on the battlefield when the equipped creature leaves.", beginner = "Artifact that attaches to creatures - stays in play even if the creature dies.", desc = "Artifact subtype. Attached to a creature using Equip. Stays if creature leaves." },
    { name = "Escalate", reminder = "Escalate [cost] (Pay this cost for each mode chosen beyond the first.)", beginner = "Pay extra for each additional mode you want to use.", desc = "Pay this cost for each mode chosen beyond the first." },
    { name = "Escape", reminder = "Escape—[cost], Exile [number] other cards from your graveyard. (You may cast this card from your graveyard for its escape cost.)", beginner = "Cast this from your graveyard by paying its mana cost plus exiling other cards from your graveyard.", desc = "Cast from graveyard by paying mana cost and exiling other cards from graveyard." },
    { name = "Eternalize", reminder = "Eternalize [cost] ([Cost], Exile this card from your graveyard: Create a token that's a copy of it, except it's a 4/4 black Zombie in addition to its other types with no mana cost. Eternalize only as a sorcery.)", beginner = "Exile this from your graveyard to create a 4/4 black Zombie token copy of it.", desc = "{Cost}, Exile from graveyard: Create a token copy (4/4 black Zombie). Sorcery speed." },
    { name = "Evoke", reminder = "Evoke [cost] (You may cast this spell for its evoke cost. If you do, it's sacrificed when it enters the battlefield.)", beginner = "Pay the cheaper evoke cost to cast this, but you must sacrifice it immediately when it enters.", desc = "You may cast this for Evoke cost. If you do, sacrifice it when it enters." },
    { name = "Evolve", reminder = "Evolve (Whenever a creature enters the battlefield under your control, if that creature has greater power or toughness than this creature, put a +1/+1 counter on this creature.)", beginner = "When a bigger creature enters under your control, this creature gets a +1/+1 counter.", desc = "Creature enters with greater power/toughness? Put a +1/+1 counter on this." },
    { name = "Exalted", reminder = "Exalted (Whenever a creature you control attacks alone, that creature gets +1/+1 until end of turn.)", beginner = "When exactly one creature attacks, it gets +1/+1 for each exalted you have.", desc = "Whenever a creature you control attacks alone, it gets +1/+1 until end of turn." },
    { name = "Exchange", reminder = "To exchange two things, swap their zones, values, or control.", beginner = "Trade or swap two things (life totals, control of permanents, etc.).", desc = "Swap two zones, values, or control of permanents." },
    { name = "Exert", reminder = "Exert (You may choose to have this creature not untap during your next untap step.)", beginner = "Choose not to untap this creature next turn to get a bonus effect now.", desc = "You may choose not to untap this creature next turn to trigger an effect." },
    { name = "Exhaust", reminder = "Custom ability - see specific card for details.", beginner = "A custom ability unique to specific cards - check the card text for what it does.", desc = "Custom Ability. See card for details." },
    { name = "Exile", reminder = "To exile an object, put it into the exile zone from wherever it is.", beginner = "Remove a card from the game - it goes to the exile zone, separated from play and graveyard.", desc = "Put card into the exile zone. It is removed from the game." },
    { name = "Expend", reminder = "Expend N — [Effect] if you have spent N or more total mana to cast spells this turn.", beginner = "Triggers when you've spent enough total mana this turn casting spells.", desc = "Ability word. Trigger when you spend a certain amount of mana this turn (e.g., Expend 4, Expend 6)." },
    { name = "Experience", reminder = "Experience counters are placed on players. Effects scale based on how many you have.", beginner = "Counters that accumulate on you (the player) - the more you get, the stronger your effects become.", desc = "Counter on player. Effects scale based on number of experience counters you have." },
    { name = "Exploit", reminder = "Exploit (When this creature enters the battlefield, you may sacrifice a creature.)", beginner = "When this enters, you may sacrifice a creature (including this one) for an additional effect.", desc = "When this enters, you may sacrifice a creature." },
    { name = "Explore", reminder = "Explore (Reveal the top card of your library. Put that card into your hand if it's a land. Otherwise, put a +1/+1 counter on this creature, then put the card back or put it into your graveyard.)", beginner = "Reveal your top card - if it's a land, add it to hand; otherwise this creature gets a +1/+1 counter.", desc = "Reveal the top card of your library. Put that card into your hand if it's a land card. Otherwise, put a +1/+1 counter on this creature, then put the card back or put it into your graveyard." },
    { name = "Extort", reminder = "Extort (Whenever you cast a spell, you may pay {W/B}. If you do, each opponent loses 1 life and you gain that much life.)", beginner = "Whenever you cast a spell, you can pay one white or black mana to drain 1 life from each opponent.", desc = "Whenever you cast a spell, you may pay {W/B}. If you do, opponents lose 1 life, you gain 1." },
    { name = "Fabricate", reminder = "Fabricate N (When this creature enters the battlefield, put N +1/+1 counters on it or create N 1/1 colorless Servo artifact creature tokens.)", beginner = "When this enters, choose to either make it bigger or create Servo tokens.", desc = "When enters, put N +1/+1 counters on it OR create N 1/1 Servo tokens." },
    { name = "Face a Villainous Choice", reminder = "Face a villainous choice — An opponent chooses one of two negative effects.", beginner = "Your opponent must choose between two bad options that affect them.", desc = "Opponent chooses one of two negative effects presented." },
    { name = "Fading", reminder = "Fading N (This permanent enters the battlefield with N fade counters on it. At the beginning of your upkeep, remove a fade counter from it. If you can't, sacrifice it.)", beginner = "This enters with N counters - remove one each turn until they're gone, then sacrifice it.", desc = "Enters with N fade counters. Remove one each upkeep. If you can't, sacrifice it." },
    { name = "Fateful Hour", reminder = "Fateful hour — [Effect] if you have 5 or less life.", beginner = "This ability is active when you're at 5 life or less.", desc = "Ability active only if you have 5 or less life." },
    { name = "Fateseal", reminder = "Fateseal N (Look at the top N cards of an opponent's library, then put any number of them on the bottom of that library and the rest on top in any order.)", beginner = "Look at the top cards of your opponent's library and rearrange or bottom them.", desc = "Look at top N cards of opponent's library. Put any number on bottom, rest on top." },
    { name = "Fathomless Descent", reminder = "Fathomless descent — [Effect] for each permanent card in your graveyard.", beginner = "The more permanent cards in your graveyard, the stronger this effect.", desc = "Effect scales with number of permanent cards in your graveyard." },
    { name = "Fear", reminder = "Fear (This creature can't be blocked except by artifact creatures and/or black creatures.)", beginner = "Only artifact or black creatures can block this.", desc = "Can't be blocked except by artifact creatures and black creatures." },
    { name = "Ferocious", reminder = "Ferocious — [Effect] if you control a creature with power 4 or greater.", beginner = "Active when you control at least one creature with 4 or more power.", desc = "Effect active if you control a creature with power 4 or greater." },
    { name = "Fight", reminder = "Fight (Each deals damage equal to its power to the other.)", beginner = "Two creatures deal damage to each other equal to their power.", desc = "Two creatures deal damage equal to their power to each other." },
    { name = "Finality", reminder = "Finality counters (If a creature with a finality counter on it would die, exile it instead.)", beginner = "When this creature would die, exile it instead and remove the finality counter.", desc = "Counter on creature. If it would die, exile it instead, then remove this counter." },
    { name = "Firebending", reminder = "Firebending — Whenever this creature attacks, add {R}. Until end of combat, you don't lose this mana as steps and phases end.", beginner = "When this attacks, you get red mana that lasts through the combat phase.", desc = "When this creature attacks, add red mana that lasts until end of combat." },
    { name = "First Strike", reminder = "First strike (This creature deals combat damage before creatures without first strike.)", beginner = "This creature deals its combat damage before normal creatures do.", desc = "Deals combat damage before creatures without first strike." },
    { name = "Flag Bearer", reminder = "Flagbearer (While an opponent is choosing targets as part of casting a spell they control or activating an ability they control, they must choose at least one Flagbearer on the battlefield if able.)", beginner = "Opponents must target this creature with their spells and abilities if able.", desc = "Opponents must target this if able." },
    { name = "Flanking", reminder = "Flanking (Whenever a creature without flanking blocks this creature, the blocking creature gets -1/-1 until end of turn.)", beginner = "Creatures without flanking get -1/-1 when they block this.", desc = "Whenever a creature without flanking blocks this, the blocker gets -1/-1 until end of turn." },
    { name = "Flash", reminder = "Flash (You may cast this spell any time you could cast an instant.)", beginner = "You can cast this at instant speed, even on your opponent's turn.", desc = "You may cast this spell any time you could cast an instant." },
    { name = "Flashback", reminder = "Flashback [cost] (You may cast this card from your graveyard for its flashback cost. Then exile it.)", beginner = "Cast this from your graveyard by paying the flashback cost, then exile it.", desc = "Cast from graveyard for cost. Then exile it." },
    { name = "Flying", reminder = "Flying (This creature can't be blocked except by creatures with flying or reach.)", beginner = "Only creatures with flying or reach can block this.", desc = "Can only be blocked by creatures with flying or reach." },
    { name = "Food", reminder = "Food tokens have '{2}, {T}, Sacrifice this artifact: You gain 3 life.'", beginner = "An artifact token you can sacrifice to pay 2 mana and gain 3 life.", desc = "Artifact Token. {2}, {T}, Sacrifice this: You gain 3 life." },
    { name = "For Mirrodin!", reminder = "For Mirrodin! (When this Equipment enters the battlefield, create a 2/2 red Rebel creature token, then attach this to it.)", beginner = "This Equipment enters with its own creature token already attached to it.", desc = "Enters with a 2/2 red Rebel token. This Equipment attaches to it." },
    { name = "Forage", reminder = "Forage (You may exile three cards from your graveyard or sacrifice a Food.)", beginner = "Pay by either exiling three cards from your graveyard or sacrificing a Food token.", desc = "Exile three cards from your graveyard or sacrifice a Food." },
    { name = "Forecast", reminder = "Forecast — [Cost], Reveal this card from your hand: [Effect]. (Activate only during your upkeep and only once each turn.)", beginner = "Reveal this from your hand during your upkeep to activate a special ability.", desc = "Reveal from hand during upkeep and pay cost: Activate effect." },
    { name = "Forestwalk", reminder = "Forestwalk (This creature can't be blocked as long as defending player controls a Forest.)", beginner = "Can't be blocked if your opponent has a Forest.", desc = "This creature is unblockable if defending player controls a Forest." },
    { name = "Foretell", reminder = "Foretell [cost] (During your turn, you may pay {2} and exile this card from your hand face down. Cast it on a later turn for its foretell cost.)", beginner = "Pay 2 mana to exile this face-down, then cast it cheaper on a future turn.", desc = "Exile face down for {2}. Cast later for its foretell cost." },
    { name = "Formidable", reminder = "Formidable — [Effect] if creatures you control have total power 8 or greater.", beginner = "Active when your creatures' powers add up to 8 or more total.", desc = "Ability word. Effect active if creatures you control have total power 8 or greater." },
    { name = "Fortify", reminder = "Fortify [cost] ([Cost]: Attach to target land you control. Fortify only as a sorcery.)", beginner = "Like equip, but for lands - attach this Fortification to one of your lands.", desc = "{Cost}: Attach to target land you control. Sorcery speed." },
    { name = "Freerunning", reminder = "Freerunning [cost] (You may cast this spell for its freerunning cost if you dealt combat damage to a player this turn with an Assassin or commander.)", beginner = "Cast this cheaper if you dealt combat damage with an Assassin or commander this turn.", desc = "Alternative cost if you dealt combat damage to a player with a creature this turn." },
    { name = "Frenzy", reminder = "Frenzy N (Whenever this creature attacks and isn't blocked, it gets +N/+0 until end of turn.)", beginner = "Gets a power boost when it attacks and isn't blocked.", desc = "Whenever this attacks and isn't blocked, it gets +N/+0 until end of turn." },
    { name = "Fuse", reminder = "Fuse (You may cast one or both halves of this card from your hand.)", beginner = "You can cast either half of this split card, or pay both costs to cast both halves together.", desc = "You may cast one or both halves of this split card." },
    { name = "Gift", reminder = "Gift (You may promise an opponent a gift as you cast this spell. If you do, [effect]. Otherwise, [alternate effect].)", beginner = "Promise a bonus to an opponent when casting to get a stronger effect for yourself.", desc = "You may promise a gift to an opponent as you cast this for an extra effect." },
    { name = "Gingerbrute ability", reminder = "This creature can't be blocked except by creatures with haste.", beginner = "Only creatures with haste can block this (unique to Gingerbrute).", desc = "Can't be blocked except by creatures with haste." },
    { name = "Goad", reminder = "Goad (Until your next turn, that creature attacks each combat if able and attacks a player other than you if able.)", beginner = "Force a creature to attack someone other than you each turn.", desc = "Target creature attacks each combat if able and attacks a player other than you." },
    { name = "Gold", reminder = "Gold tokens have 'Sacrifice this artifact: Add one mana of any color.'", beginner = "An artifact token you can sacrifice for one mana of any color.", desc = "Artifact Token. Sacrifice this: Add one mana of any color." },
    { name = "Graft", reminder = "Graft N (This permanent enters the battlefield with N +1/+1 counters on it. Whenever another creature enters the battlefield, you may move a +1/+1 counter from this permanent onto it.)", beginner = "Enters with counters that you can move to other creatures as they enter the battlefield.", desc = "Enters with counters. When another enters, you may move a counter from this to it." },
    { name = "Grandeur", reminder = "Grandeur — Discard another card with the same name as this permanent: [Effect].", beginner = "Discard a copy of this card to activate a powerful ability.", desc = "Discard another card named this: Trigger effect." },
    { name = "Gravestorm", reminder = "Gravestorm (When you cast this spell, copy it for each permanent that was put into a graveyard from the battlefield this turn.)", beginner = "This spell copies once for each permanent that died this turn.", desc = "Copy this spell for each permanent put into a graveyard this turn." },
    { name = "Harmonize", reminder = "Custom ability or card name - see specific card for details.", beginner = "Not a keyword ability - likely refers to the card name 'Harmonize'.", desc = "Trigger upon entry? (Verify card context)." },
    { name = "Haste", reminder = "Haste (This creature can attack and {T} as soon as it comes under your control.)", beginner = "This creature can attack and use tap abilities immediately without waiting a turn.", desc = "This creature can attack and tap as soon as it comes under your control." },
    { name = "Haunt", reminder = "Haunt (When this spell card is put into a graveyard after resolving, exile it haunting target creature.)", beginner = "When this resolves or a creature with haunt dies, exile it attached to a creature to trigger later.", desc = "When this/creature dies, exile this card encoded on a target creature." },
    { name = "Hellbent", reminder = "Hellbent — [Effect] if you have no cards in hand.", beginner = "Active when your hand is empty.", desc = "Effect active if you have no cards in hand." },
    { name = "Heroic", reminder = "Heroic — Whenever you cast a spell that targets this creature, [effect].", beginner = "Triggers whenever you cast a spell that targets this creature.", desc = "Trigger whenever you cast a spell that targets this creature." },
    { name = "Hexproof", reminder = "Hexproof (This permanent can't be the target of spells or abilities your opponents control.)", beginner = "Your opponents can't target this with their spells or abilities.", desc = "Cannot be the target of spells or abilities your opponents control." },
    { name = "Hidden Agenda", reminder = "Hidden agenda (Start the game with this conspiracy face down in the command zone and secretly choose a card name. You may turn this conspiracy face up any time and reveal that name.)", beginner = "Secretly choose a card name at game start and reveal it when needed (Conspiracy format).", desc = "Start game with this face down in command zone. Secretly name a card." },
    { name = "Hideaway", reminder = "Hideaway N (When this permanent enters the battlefield, look at the top N cards of your library, exile one face down, then put the rest on the bottom in a random order.)", beginner = "Look at the top cards when this enters, hide one to cast later when the condition is met.", desc = "Enters tapped. Exile top 4 cards, choose one. Play it later for free if condition met." },
    { name = "Horsemanship", reminder = "Horsemanship (This creature can't be blocked except by creatures with horsemanship.)", beginner = "Basically unblockable since very few creatures have horsemanship.", desc = "Can't be blocked except by creatures with horsemanship." },
    { name = "Impending", reminder = "Impending [cost] (You may cast this spell for its impending cost. If you do, it enters with N time counters and isn't a creature until the last is removed.)", beginner = "Cast cheaper as a countdown enchantment that becomes a creature when time runs out.", desc = "Cast for alternative cost with time counters. Isn't a creature until counters removed." },
    { name = "Imprint", reminder = "Imprint — [Instructions for exiling card(s). The exiled cards are 'imprinted' and referenced by other abilities.]", beginner = "Exile a card to give this permanent abilities based on the exiled card.", desc = "Exile card to give this abilities." },
    { name = "Improvise", reminder = "Improvise (Your artifacts can help cast this spell. Each artifact you tap after you're done activating mana abilities pays for {1}.)", beginner = "Tap your artifacts to help pay for this spell - each counts as one mana.", desc = "Your artifacts can help cast this spell. Tap artifact for {1}." },
    { name = "Increment", reminder = "Increment (Whenever you cast a spell, if the amount of mana you spent is greater than this creature's power or toughness, put a +1/+1 counter on this creature.)", beginner = "Whenever you cast a spell, if you spent more mana than this creature's power or toughness, it gets a +1/+1 counter.", desc = "Triggers when you cast a spell. If the mana spent exceeds this creature's power or toughness, put a +1/+1 counter on it." },
    { name = "Incubate", reminder = "Incubate N (Create an Incubator token with N +1/+1 counters on it. It has '{2}: Transform this artifact.' It transforms into a 0/0 Phyrexian artifact creature.)", beginner = "Create a token with counters that you can pay 2 to flip into a Phyrexian creature.", desc = "Create Incubator token with N +1/+1 counters. ({2}: Transform to 0/0 Phyrexian)." },
    { name = "Incubator", reminder = "Incubator tokens are transforming double-faced artifact tokens with '{2}: Transform this artifact.' They transform into 0/0 Phyrexian artifact creatures.", beginner = "A token that starts as an artifact with counters and can be transformed into a creature.", desc = "Token that enters with +1/+1 counters. {2}: Transform into 0/0 Phyrexian artifact creature." },
    { name = "Indestructible", reminder = "Indestructible (Damage and effects that say \"destroy\" don't destroy this permanent.)", beginner = "Can't be destroyed by damage or destroy effects (can still be exiled or sacrificed).", desc = "Cannot be destroyed by damage or 'destroy' effects." },
    { name = "Infect", reminder = "Infect (This creature deals damage to creatures in the form of -1/-1 counters and to players in the form of poison counters.)", beginner = "Deals damage as -1/-1 counters to creatures and poison counters to players.", desc = "Deals damage to creatures as -1/-1 counters and to players as poison counters." },
    { name = "Infusion", reminder = "Infusion — [Effect] if you gained life this turn.", beginner = "Active if you gained life this turn — creatures with this ability have a triggered or static effect that requires life gain.", desc = "Ability word (Secrets of Strixhaven, 2026). Condition active if you gained life this turn. Used by Witherbloom mages." },
    { name = "Ingest", reminder = "Ingest (Whenever this creature deals combat damage to a player, that player exiles the top card of their library.)", beginner = "When this deals combat damage to a player, they exile the top card of their library.", desc = "Whenever this creature deals combat damage to a player, that player exiles top card of library." },
    { name = "Initiative", reminder = "The initiative is a designation a player can have. At the beginning of your upkeep, if you have the initiative, venture into Undercity.", beginner = "A designation like monarch - venture into the Undercity dungeon each upkeep.", desc = "Designation. At your upkeep, venture into Undercity. If you complete it, venture again." },
    { name = "Inspired", reminder = "Inspired — Whenever this creature becomes untapped, [effect].", beginner = "Triggers at the start of your turn when this untaps.", desc = "Ability word. Trigger whenever this creature becomes untapped." },
    { name = "Intimidate", reminder = "Intimidate (This creature can't be blocked except by artifact creatures and/or creatures that share a color with it.)", beginner = "Can only be blocked by artifact creatures or creatures that share a color with it.", desc = "Can't be blocked except by artifact creatures or creatures that share a color with it." },
    { name = "Investigate", reminder = "Investigate (Create a Clue token. It's an artifact with '{2}, Sacrifice this artifact: Draw a card.')", beginner = "Create a Clue token that you can sacrifice for 2 mana to draw a card.", desc = "Create a Clue token. ({2}, Sacrifice: Draw a card)." },
    { name = "Islandwalk", reminder = "Islandwalk (This creature can't be blocked as long as defending player controls an Island.)", beginner = "Can't be blocked if your opponent has an Island.", desc = "This creature is unblockable if defending player controls an Island." },
    { name = "Join Forces", reminder = "Join forces — Starting with you, each player may pay [cost]. [Effect] for each player who paid.", beginner = "Each player can pay to make the effect stronger - the more who pay, the bigger the effect.", desc = "All players may pay mana to boost this spell's effect." },
    { name = "Jump-Start", reminder = "Jump-start (You may cast this card from your graveyard by discarding a card in addition to paying its other costs. Then exile this card.)", beginner = "Cast from your graveyard by discarding a card, then exile it.", desc = "Cast from graveyard by discarding a card. Exile it after." },
    { name = "Junk", reminder = "Junk tokens are artifact tokens with '{T}, Sacrifice this artifact: Exile the top card of your library. You may play that card this turn.'", beginner = "A token you can sacrifice to exile and potentially play the top card of your library.", desc = "Artifact Token. {T}, Sacrifice this: Exile top card of library. Play it this turn." },
    { name = "Kicker (Multikicker)", reminder = "Kicker [cost] (You may pay an additional [cost] as you cast this spell.) Multikicker (You may pay an additional [cost] any number of times as you cast this spell.)", beginner = "Pay extra when casting for bonus effects - multikicker can be paid multiple times.", desc = "You may pay an additional cost (any number of times) as you cast for a bonus." },
    { name = "Kindred", reminder = "Kindred is a card type (formerly called Tribal). Kindred cards can have creature types even if they're not creatures.", beginner = "A card type that lets non-creature spells have creature types for tribal synergies.", desc = "Card type (formerly Tribal). Allows noncreature cards to have creature types." },
    { name = "Kinship", reminder = "Kinship — At the beginning of your upkeep, you may look at the top card of your library. If it shares a creature type with this creature, you may reveal it. If you do, [effect].", beginner = "Look at your top card each upkeep and get a bonus if it shares a creature type.", desc = "At upkeep, look at top card. If it shares creature type, reveal for effect." },
    { name = "Landfall", reminder = "Landfall — Whenever a land enters the battlefield under your control, [effect].", beginner = "Triggers whenever you play a land.", desc = "Trigger whenever a land enters the battlefield under your control." },
    { name = "Landwalk", reminder = "[Land type]walk (This creature can't be blocked as long as defending player controls a [land type].)", beginner = "Can't be blocked if your opponent controls the specified land type.", desc = "This creature is unblockable if defending player controls a land of the specified type." },
    { name = "Learn", reminder = "Learn (You may reveal a Lesson card you own from outside the game and put it into your hand, or discard a card to draw a card.)", beginner = "Either grab a Lesson from your sideboard or discard to draw.", desc = "Discard a card to draw a card, OR reveal a Lesson from outside the game." },
    { name = "Level-Up", reminder = "Level up [cost] ([Cost]: Put a level counter on this. Level up only as a sorcery.)", beginner = "Pay to add level counters - the creature gets stronger abilities at certain level thresholds.", desc = "{Cost}: Put a level counter on this. (Sorcery speed). It gets abilities based on level." },
    { name = "Lieutenant", reminder = "Lieutenant — [Effect] as long as you control your commander.", beginner = "Active when your commander is on the battlefield.", desc = "Ability word. Effect active if you control your commander." },
    { name = "Lifelink", reminder = "Lifelink (Damage dealt by this creature also causes you to gain that much life.)", beginner = "You gain life equal to the damage this creature deals.", desc = "Damage dealt by this creature also causes you to gain that much life." },
    { name = "Living Metal", reminder = "Living metal (As long as it's your turn, this Vehicle is also a creature.)", beginner = "This Vehicle is automatically a creature during your turn without needing to crew it.", desc = "As long as it's your turn, this Vehicle is also a creature." },
    { name = "Living Weapon", reminder = "Living weapon (When this Equipment enters the battlefield, create a 0/0 black Phyrexian Germ creature token, then attach this to it.)", beginner = "This Equipment enters with its own creature token already equipped.", desc = "When this Equipment enters, create 0/0 Black Germ token, then attach this to it." },
    { name = "Madness", reminder = "Madness [cost] (If you discard this card, discard it into exile. When you do, cast it for its madness cost or put it into your graveyard.)", beginner = "When you discard this, you can cast it for its madness cost instead of putting it in the graveyard.", desc = "If you discard this card, you may cast it for its madness cost instead." },
    { name = "Magecraft", reminder = "Magecraft — Whenever you cast or copy an instant or sorcery spell, [effect].", beginner = "Triggers whenever you cast or copy an instant or sorcery.", desc = "Trigger whenever you cast or copy an instant or sorcery spell." },
    { name = "Manifest", reminder = "Manifest (Put that card onto the battlefield face down as a 2/2 creature. Turn it face up any time for its mana cost if it's a creature card.)", beginner = "Put a card face down as a 2/2 creature - flip it up later if it's a creature.", desc = "Put top card of library onto battlefield face down as 2/2 creature." },
    { name = "Manifest Dread", reminder = "Manifest dread (Look at the top two cards of your library. Put one onto the battlefield face down as a 2/2 creature and the other into your graveyard. Turn that face-down permanent face up any time for its mana cost if it's a creature card.)", beginner = "Look at top two cards, manifest one face-down and mill the other.", desc = "Look at top 2 cards. Manifest one, graveyard the other." },
    { name = "Map", reminder = "Map tokens are artifact tokens with '{1}, {T}, Sacrifice this artifact: Target creature you control explores. Activate only as a sorcery.'", beginner = "A token you can sacrifice to make a creature explore.", desc = "Artifact Token. {1}, {T}, Sacrifice this: Target creature explores. Sorcery speed." },
    { name = "Mayhem", reminder = "Mayhem — Abilities that trigger when villains or certain evil-themed permanents enter or attack.", beginner = "A set-specific ability word from Universes Beyond villains.", desc = "Trigger abilities associated with villains." },
    { name = "Meld", reminder = "Meld ([This card] melds with [other card]. Exile them, then meld them and return them to the battlefield transformed under their owner's control.)", beginner = "Exile two specific cards together to combine them into one huge transformed card.", desc = "Exile two specific cards, return them combined into one giant permanent." },
    { name = "Melee", reminder = "Melee (Whenever this creature attacks, it gets +1/+1 until end of turn for each opponent you attacked this combat.)", beginner = "Gets +1/+1 for each different opponent you're attacking this turn.", desc = "Gets +1/+1 until end of turn for each opponent you attacked this combat." },
    { name = "Menace", reminder = "Menace (This creature can't be blocked except by two or more creatures.)", beginner = "Opponents need at least two creatures to block this.", desc = "Can't be blocked except by two or more creatures." },
    { name = "Mentor", reminder = "Mentor (Whenever this creature attacks, put a +1/+1 counter on target attacking creature with lesser power.)", beginner = "When this attacks, boost a smaller attacking creature with a +1/+1 counter.", desc = "Attack: Put a +1/+1 counter on target attacking creature with lesser power." },
    { name = "Metalcraft", reminder = "Metalcraft — [Effect] if you control three or more artifacts.", beginner = "Active when you control three or more artifacts.", desc = "Effect active if you control three or more artifacts." },
    { name = "Mill", reminder = "Mill (To mill a card, put that card from the top of your library into your graveyard.)", beginner = "Put cards from the top of a library into that player's graveyard.", desc = "For a player to mill a number of cards, that player puts that many cards from the top of their library into their graveyard." },
    { name = "Miracle", reminder = "Miracle [cost] (You may cast this card for its miracle cost when you draw it if it's the first card you drew this turn.)", beginner = "If this is the first card you draw in a turn, you can cast it for its cheaper miracle cost.", desc = "You may cast this for Miracle cost if it's the first card you drew this turn." },
    { name = "Mobilize", reminder = "Custom ability or likely a card name - see specific card for details.", beginner = "Not a standard keyword - check the specific card for what it does.", desc = "Custom Ability? Or card name. See card." },
    { name = "Modified", reminder = "Modified (A creature is modified if it has an Equipment or Aura attached to it or has a counter on it.)", beginner = "A creature is 'modified' if it's equipped, enchanted by your Aura, or has counters.", desc = "Ability word. Refers to a creature that is equipped, enchanted by an Aura you control, or has a counter on it." },
    { name = "Modular", reminder = "Modular N (This creature enters the battlefield with N +1/+1 counters on it. When it dies, you may put its +1/+1 counters on target artifact creature.)", beginner = "When this dies, move its +1/+1 counters to another artifact creature.", desc = "Enters with N +1/+1 counters. When it dies, put its counters on target artifact creature." },
    { name = "Monarch", reminder = "The monarch is a designation a player can have. At the beginning of your end step, if you're the monarch, you draw a card. Whenever a creature deals combat damage to the monarch, its controller becomes the monarch.", beginner = "Being the monarch lets you draw an extra card each turn, but opponents can steal it by dealing combat damage to you.", desc = "Designation. At your end step, draw a card. If you take combat damage, attacker becomes Monarch." },
    { name = "Monstrosity", reminder = "Monstrosity N ([Cost]: If this creature isn't monstrous, put N +1/+1 counters on it and it becomes monstrous.)", beginner = "Pay once to make this permanently bigger and unlock 'monstrous' bonuses.", desc = "{Cost}: If not monstrous, put N +1/+1 counters on it and it becomes monstrous." },
    { name = "Morbid", reminder = "Morbid — [Effect] if a creature died this turn.", beginner = "Active if any creature died this turn.", desc = "Effect active if a creature died this turn." },
    { name = "More Than Meets the Eye", reminder = "More Than Meets the Eye [cost] (You may cast this card converted for [cost].)", beginner = "Pay the alternate cost to cast this as its other mode (Transformers mechanic).", desc = "You may cast this card converted for its alternative cost." },
    { name = "Morph", reminder = "Morph [cost] (You may cast this card face down as a 2/2 creature for {3}. Turn it face up any time for its morph cost.)", beginner = "Cast face-down as a 2/2 for 3 mana, then flip it up later by paying its morph cost.", desc = "Cast face down as 2/2 for {3}. Turn face up anytime for morph cost." },
    { name = "Mountainwalk", reminder = "Mountainwalk (This creature can't be blocked as long as defending player controls a Mountain.)", beginner = "Can't be blocked if your opponent has a Mountain.", desc = "This creature is unblockable if defending player controls a Mountain." },
    { name = "Mutagen", reminder = "Mutagen tokens have '{1}, {T}, Sacrifice this token: Put a +1/+1 counter on target creature. Activate only as a sorcery.'", beginner = "An artifact token you can tap and sacrifice for 1 mana to put a +1/+1 counter on any creature.", desc = "Predefined Artifact Token — Mutagen. {1}, {T}, Sacrifice this: Put a +1/+1 counter on target creature. Activate only as a sorcery. (Introduced in Teenage Mutant Ninja Turtles 2026.)" },
    { name = "Mutate", reminder = "Mutate [cost] (If you cast this spell for its mutate cost, put it over or under target non-Human creature you own. They mutate into the creature on top plus all abilities from under it.)", beginner = "Cast this onto another creature to merge them into one super creature with combined abilities.", desc = "Cast this over or under target non-Human creature. They mutate into one creature." },
    { name = "Myriad", reminder = "Myriad (Whenever this creature attacks, for each opponent other than defending player, you may create a token that's a copy of this creature that's tapped and attacking that player or a planeswalker they control. Exile the tokens at end of combat.)", beginner = "When this attacks, create token copies attacking each other opponent, then exile them after combat.", desc = "Attack: Create token copies tapped and attacking each other opponent. Exile at end of combat." },
    { name = "Nightbound", reminder = "Nightbound (If a player casts at least two spells during their own turn, it becomes day next turn.)", beginner = "If it becomes day, this transforms back to its daybound side.", desc = "As it becomes day, if this permanent is back face up, transform it." },
    { name = "Ninjutsu", reminder = "Ninjutsu [cost] ([Cost], Return an unblocked attacker you control to hand: Put this card onto the battlefield from your hand tapped and attacking.)", beginner = "Return an unblocked attacker to your hand to sneak this creature into play attacking.", desc = "{Cost}, Return unblocked attacker to hand: Put this onto battlefield attacking." },
    { name = "Nonbasic Landwalk", reminder = "Nonbasic landwalk (This creature can't be blocked as long as defending player controls a nonbasic land.)", beginner = "Can't be blocked if your opponent has any nonbasic lands.", desc = "This creature is unblockable if defending player controls a nonbasic land." },
    { name = "Offering", reminder = "[Type] offering (You may cast this card any time you could cast an instant by sacrificing a [type] and paying the difference in mana costs between this and that creature. Mana cost includes color.)", beginner = "Sacrifice a creature of the specified type to cast this at instant speed for a reduced cost.", desc = "You may cast this any time you could cast an instant by sacrificing a [Type] and paying difference." },
    { name = "Offspring", reminder = "Offspring [cost] (You may pay an additional [cost] as you cast this spell. If you do, when this permanent enters the battlefield, create a 1/1 token copy of it.)", beginner = "Pay extra to create a 1/1 token copy when this enters.", desc = "You may pay extra cost. If you do, create a 1/1 token copy when this enters." },
    { name = "Oil", reminder = "Oil counters are a counter type used by Phyrexian cards for various abilities.", beginner = "A counter type used by Phyrexians for timing abilities or as a resource.", desc = "Counter used by Phyrexian cards for various abilities (timer, payment, scaling)." },
    { name = "Open an Attraction", reminder = "Open an Attraction (Put the top card of your Attraction deck onto the battlefield.)", beginner = "Put the top card of your special Attraction deck onto the battlefield (Un-sets).", desc = "Put top card of your Attraction deck onto battlefield." },
    { name = "Opus", reminder = "Opus — Whenever you cast an instant or sorcery spell, [effect]. If five or more mana was spent to cast that spell, [bigger effect].", beginner = "Whenever you cast an instant or sorcery spell, something happens. If you spent 5 or more mana on it, the effect is bigger.", desc = "Ability word. Triggers when you cast an instant or sorcery spell, with an enhanced effect if five or more mana was spent." },
    { name = "Outlast", reminder = "Outlast [cost] ([Cost], {T}: Put a +1/+1 counter on this creature. Outlast only as a sorcery.)", beginner = "Tap this during your main phase to put a +1/+1 counter on it.", desc = "{Cost}, {T}: Put a +1/+1 counter on this. Sorcery speed." },
    { name = "Overload", reminder = "Overload [cost] (You may cast this spell for its overload cost. If you do, change its text by replacing all instances of \"target\" with \"each.\")", beginner = "Pay the overload cost to affect all valid targets instead of just one.", desc = "You may cast for Overload cost. If you do, change its text from 'target' to 'each'." },
    { name = "Pack Tactics", reminder = "Pack tactics — [Effect] if you attacked with creatures with total power 6 or greater this combat.", beginner = "Active when your attacking creatures have 6+ total power.", desc = "Ability word. Effect active if you attacked with creatures with total power 6 or greater." },
    { name = "Paradigm", reminder = "Paradigm (Then exile this spell. After you first resolve a spell with this name, you may cast a copy of it from exile without paying its mana cost at the beginning of each of your first main phases.)", beginner = "When this spell resolves, exile it. After the first time, you get a free copy at the start of each of your turns for the rest of the game.", desc = "Keyword ability (Secrets of Strixhaven, 2026). When this resolves, exile it. After you first resolve a Paradigm spell, a delayed trigger creates a free copy at the beginning of each of your first main phases for the rest of the game." },
    { name = "Paradox", reminder = "Paradox — Whenever you cast a spell from anywhere other than your hand, [effect].", beginner = "Triggers when you cast spells from graveyard, exile, or other zones.", desc = "Ability word. Trigger when you cast a spell from anywhere other than your hand." },
    { name = "Parley", reminder = "Parley — Each player reveals the top card of their library. For each nonland card revealed this way, [effect]. Then each player draws a card.", beginner = "Everyone reveals their top card and draws - effects scale based on what was revealed.", desc = "Ability word. Each player reveals the top card of their library and draws that card." },
    { name = "Partner", reminder = "Partner (You can have two commanders if both have Partner.)", beginner = "You can play with two commanders instead of one, provided they both have this ability.", desc = "You can have two commanders if both have Partner." },
    { name = "Persist", reminder = "Persist (When this permanent dies, if it had no -1/-1 counters on it, return it to the battlefield under its owner's control with a -1/-1 counter on it.)", beginner = "When this dies, it comes back once with a -1/-1 counter.", desc = "When this dies, if it had no -1/-1 counters, return it with a -1/-1 counter." },
    { name = "Phasing", reminder = "Phasing (This phases in or out before you untap during each of your untap steps. While it's phased out, it's treated as though it doesn't exist.)", beginner = "Disappears and reappears every other turn.", desc = "Phases out/in during untap. Treated as if it doesn't exist while phased out." },
    { name = "Plainswalk", reminder = "Plainswalk (This creature can't be blocked as long as defending player controls a Plains.)", beginner = "Can't be blocked if your opponent has a Plains.", desc = "This creature is unblockable if defending player controls a Plains." },
    { name = "Planeswalk", reminder = "Planeswalk (Put each face-up plane card and phenomenon card on the bottom of its owner's planar deck, then move the top card of your planar deck off that deck and turn it face up.)", beginner = "Move to a new plane in Planechase format.", desc = "Put each face-up plane card on the bottom of its owner's planar deck, then move the top card of your planar deck off that deck and turn it face up." },
    { name = "Play", reminder = "To play a land or cast a spell.", beginner = "The general term for either casting a spell or playing a land.", desc = "To cast a spell or play a land." },
    { name = "Plot", reminder = "Plot [cost] ([Cost], Exile this card from your hand: You may cast it on a later turn without paying its mana cost. Plot only as a sorcery.)", beginner = "Pay to exile this from your hand, then cast it for free on a later turn.", desc = "Exile for Plot cost. Cast it as a sorcery on a later turn without paying mana cost." },
    { name = "Poison", reminder = "Poison counters are a counter type that can be given to players. A player with ten or more poison counters loses the game.", beginner = "Counters on players - get 10 poison counters and you lose the game.", desc = "Counter on player. If you have 10, you lose the game." },
    { name = "Poisonous", reminder = "Poisonous N (Whenever this creature deals combat damage to a player, that player gets N poison counters.)", beginner = "Gives poison counters when it deals combat damage to a player.", desc = "Whenever this deals combat damage to a player, that player gets N poison counters." },
    { name = "Populate", reminder = "Populate (Create a token that's a copy of a creature token you control.)", beginner = "Copy one of your creature tokens.", desc = "Create a token that is a copy of a creature token you control." },
    { name = "Powerstone", reminder = "Powerstone tokens have '{T}: Add {C}. This mana can't be spent to cast a nonartifact spell.'", beginner = "An artifact token that taps for colorless mana, but only for artifact spells.", desc = "Artifact Token. {T}: Add {C}. Can't be spent on nonartifact spells." },
    { name = "Prepared", reminder = "(While it's prepared, you may cast a copy of its spell. Doing so unprepares it.)", beginner = "When this creature meets a condition, it becomes prepared — you can then cast a free copy of its associated spell, which unprepares it.", desc = "Named mechanic. A creature becomes prepared via a trigger condition. While prepared, you may cast a free copy of its paired spell. Casting it unprepares the creature." },
    { name = "Proliferate", reminder = "Proliferate (Choose any number of permanents and/or players, then give each another counter of each kind already there.)", beginner = "Add one more of each type of counter already on any permanents or players you choose.", desc = "Choose any players/permanents with counters. Give them one more of each kind." },
    { name = "Protection", reminder = "Protection from [quality] (This can't be blocked, targeted, dealt damage, enchanted, or equipped by anything [quality].)", beginner = "Can't be blocked, targeted, damaged, enchanted, or equipped by the specified quality.", desc = "Can't be damaged, enchanted, equipped, blocked, or targeted by anything with specified quality." },
    { name = "Prototype", reminder = "Prototype [mana cost] — [power]/[toughness] (You may cast this spell with different mana cost, color, and size. It keeps its abilities and types.)", beginner = "Cast this cheaper as a smaller creature with the same abilities.", desc = "You may cast this spell with different mana cost, color, and size." },
    { name = "Provoke", reminder = "Provoke (Whenever this creature attacks, you may have target creature defending player controls untap and block it if able.)", beginner = "Forces an opponent's creature to untap and block this when it attacks.", desc = "When this attacks, you may have target creature untap and block it." },
    { name = "Prowess", reminder = "Prowess (Whenever you cast a noncreature spell, this creature gets +1/+1 until end of turn.)", beginner = "Gets +1/+1 until end of turn when you cast instant or sorcery spells.", desc = "Whenever you cast a noncreature spell, this creature gets +1/+1 until end of turn." },
    { name = "Prowl", reminder = "Prowl [cost] (You may cast this for its prowl cost if you dealt combat damage to a player this turn with a [creature type].)", beginner = "Cast this cheaper if you dealt combat damage with a creature of the specified type this turn.", desc = "You may cast for Prowl cost if you dealt combat damage with a creature of same type." },
    { name = "Rad (Radiation)", reminder = "Rad counters are a counter type on players. At the beginning of your precombat main phase, mill cards equal to the number of rad counters you have. For each nonland card milled this way, you lose 1 life and a rad counter.", beginner = "Counters that make you mill cards and lose life during your precombat main phase.", desc = "Counter on player. At precombat main: Mill cards equal to rads. For each nonland milled, lose 1 life and 1 rad." },
    { name = "Radiance", reminder = "Radiance — [Effect] target permanent and each other permanent that shares a color with it.", beginner = "Affects the target and all other permanents that share any color with it.", desc = "Target and each other permanent that shares a color with it." },
    { name = "Raid", reminder = "Raid — [Effect] if you attacked this turn.", beginner = "Bonus effect if you attacked with a creature this turn.", desc = "Effect active if you attacked with a creature this turn." },
    { name = "Rally", reminder = "Rally — Whenever [this permanent] or another Ally enters the battlefield, [effect].", beginner = "Triggers when this Ally or another Ally enters the battlefield.", desc = "Trigger whenever this or another Ally enters battlefield." },
    { name = "Rampage", reminder = "Rampage N (Whenever this creature becomes blocked, it gets +N/+N until end of turn for each creature blocking it beyond the first.)", beginner = "Gets a power boost for each creature blocking it after the first.", desc = "Gets +N/+N for each creature blocking it beyond the first." },
    { name = "Ravenous", reminder = "Ravenous (This creature enters the battlefield with X +1/+1 counters on it. If X is 5 or more, draw a card when it enters.)", beginner = "Enters with X +1/+1 counters and draws a card if X is 5 or more.", desc = "Enters with X +1/+1 counters. If X is 5 or more, draw a card." },
    { name = "Reach", reminder = "Reach (This creature can block creatures with flying.)", beginner = "Can block flying creatures.", desc = "Can block creatures with flying." },
    { name = "Read Ahead", reminder = "Read ahead (Choose a chapter and start with that many lore counters. Add one after your draw step. Skipped chapters don't trigger. Sacrifice after the last chapter.)", beginner = "Start this Saga at a later chapter of your choice.", desc = "Start a Saga at any chapter you choose." },
    { name = "Rebound", reminder = "Rebound (If you cast this spell from your hand, exile it as it resolves. At the beginning of your next upkeep, you may cast this card from exile without paying its mana cost.)", beginner = "Cast it again for free next turn.", desc = "Exile as it resolves. Cast again for free at your next upkeep." },
    { name = "Reconfigure", reminder = "Reconfigure [cost] ([Cost]: Attach to target creature you control; or unattach from a creature. Reconfigure only as a sorcery. While attached, this isn't a creature.)", beginner = "Can be either a creature or an Equipment - switch modes at sorcery speed.", desc = "{Cost}: Attach to creature / Unattach (becomes creature). Sorcery speed." },
    { name = "Recover", reminder = "Recover [cost] (When a creature is put into your graveyard from the battlefield, you may pay [cost]. If you do, return this card from your graveyard to your hand. Otherwise, exile this card.)", beginner = "When a creature dies, pay to return this from graveyard to hand or exile it.", desc = "{Cost}: Return from graveyard when a creature dies. If not, exile this." },
    { name = "Regenerate", reminder = "Regenerate (The next time this permanent would be destroyed this turn, it isn't. Instead tap it, remove all damage from it, and remove it from combat.)", beginner = "Create a shield that prevents this from being destroyed once - taps it instead.", desc = "Creates a replacement effect that protects a permanent the next time it would be destroyed this turn. Tapped, removed from combat, damage removed." },
    { name = "Reinforce", reminder = "Reinforce N—[cost] ([Cost], Discard this card: Put N +1/+1 counters on target creature.)", beginner = "Discard this to put +1/+1 counters on a creature.", desc = "{Cost}, Discard this card: Put N +1/+1 counters on target creature." },
    { name = "Renew", reminder = "Renew is a custom ability. See the specific card for details.", beginner = "A custom mechanic - check the individual card for what it does.", desc = "Custom Ability. See card for details." },
    { name = "Renown", reminder = "Renown N (When this creature deals combat damage to a player, if it isn't renowned, put N +1/+1 counters on it and it becomes renowned.)", beginner = "Deal combat damage to a player once to get +1/+1 counters and become renowned.", desc = "When deals combat damage to player, if not renowned, put +1/+1 counter on it." },
    { name = "Repartee", reminder = "Repartee — Whenever you cast an instant or sorcery spell that targets a creature, [effect].", beginner = "Whenever you cast an instant or sorcery spell that targets a creature, something happens.", desc = "Ability word. Triggers whenever you cast an instant or sorcery spell that targets a creature." },
    { name = "Replicate", reminder = "Replicate [cost] (When you cast this spell, copy it for each time you paid its replicate cost. You may choose new targets for the copies.)", beginner = "Pay extra to create additional copies of this spell.", desc = "When you cast this, copy it for each time you paid its replicate cost." },
    { name = "Retrace", reminder = "Retrace (You may cast this card from your graveyard by discarding a land card in addition to paying its other costs.)", beginner = "Cast from your graveyard by discarding a land.", desc = "You may cast this card from your graveyard by discarding a land card in addition to paying cost." },
    { name = "Reveal", reminder = "Reveal (Show a card to all players.)", beginner = "Show a card from a hidden zone to all players.", desc = "Show card to all players." },
    { name = "Revolt", reminder = "Revolt — [Effect] if a permanent you controlled left the battlefield this turn.", beginner = "Active if any of your permanents left the battlefield this turn.", desc = "Effect active if a permanent you controlled left the battlefield this turn." },
    { name = "Riot", reminder = "Riot (This creature enters the battlefield with your choice of a +1/+1 counter or haste.)", beginner = "Choose whether this enters with a +1/+1 counter or haste.", desc = "Enters with your choice of a +1/+1 counter or haste." },
    { name = "Ripple", reminder = "Ripple N (When you cast this spell, you may reveal the top N cards of your library. You may cast spells with the same name as this spell from among them without paying their mana costs. Put the rest on the bottom of your library.)", beginner = "When cast, reveal top N cards and cast copies of this spell for free from among them.", desc = "Reveal top N cards. You may cast cards with same name without paying mana cost." },
    { name = "Role", reminder = "Roles are enchantment tokens attached to creatures. Each creature can have only one Role at a time. When a new Role is attached, the previous one is put into its owner's graveyard.", beginner = "A special Aura token - creatures can only have one Role, new ones replace old ones.", desc = "Aura Token attached to creature. Only one Role per player per creature (oldest is graveyard)." },
    { name = "Roll to Visit", reminder = "Roll to visit your Attractions (Roll a six-sided die. Visit each Attraction with that number lit up on its Lights.)", beginner = "Roll a die to trigger Attractions with that number (Un-sets mechanic).", desc = "Roll die. Trigger ability of Attraction with that number lit up." },
    { name = "Sacrifice", reminder = "Sacrifice (Put a permanent you control into its owner's graveyard.)", beginner = "Put one of your own permanents into your graveyard (can't be prevented).", desc = "Put a permanent you control into owner's graveyard. (Cannot be prevented)." },
    { name = "Saddle", reminder = "Saddle N (Tap any number of other creatures you control with total power N or more: This Mount becomes saddled until end of turn. Saddle only as a sorcery.)", beginner = "Tap creatures with total power N to turn this Mount into a creature this turn.", desc = "Tap creatures with power N: Mount becomes a creature until end of turn. Sorcery speed." },
    { name = "Scavenge", reminder = "Scavenge [cost] ([Cost], Exile this card from your graveyard: Put a number of +1/+1 counters equal to this card's power on target creature. Scavenge only as a sorcery.)", beginner = "Exile this from your graveyard to move its power as +1/+1 counters onto another creature.", desc = "{Cost}, Exile from graveyard: Put +1/+1 counters equal to power on target creature." },
    { name = "Scry", reminder = "Scry N (Look at the top N cards of your library, then put any number of them on the bottom of your library and the rest on top in any order.)", beginner = "Look at the top N cards and rearrange them - send bad cards to the bottom.", desc = "Look at the top N cards of your library, then put any number of them on the bottom of your library and the rest on top in any order." },
    { name = "Search", reminder = "Search your library (Look through your library for a card that meets specific criteria.)", beginner = "Look through your library to find a specific card.", desc = "Look through library for a specific card." },
    { name = "Secret Council", reminder = "Secret council — Each player secretly votes for [options], then the votes are revealed and tallied.", beginner = "All players vote secretly at the same time, then reveal votes together.", desc = "Ability word. Each player secretly votes, then votes are revealed simultaneously." },
    { name = "Set in Motion", reminder = "Set a scheme in motion (Move the top card of your scheme deck off that deck and turn it face up.)", beginner = "Reveal the top scheme card in Archenemy format.", desc = "Move a scheme off the top of your scheme deck and turn it face up in an Archenemy game." },
    { name = "Shadow", reminder = "Shadow (This creature can block or be blocked by only creatures with shadow.)", beginner = "Can only block or be blocked by other shadow creatures.", desc = "This creature can block or be blocked by only creatures with shadow." },
    { name = "Shield", reminder = "Shield counters (If a permanent with a shield counter on it would be dealt damage or destroyed, remove a shield counter from it instead.)", beginner = "Counter that absorbs one instance of damage or destruction.", desc = "Counter. If permanent would be damaged or destroyed, remove a shield counter instead." },
    { name = "Shroud", reminder = "Shroud (This permanent can't be the target of spells or abilities.)", beginner = "Can't be targeted by any spells or abilities, including your own.", desc = "This permanent cannot be the target of spells or abilities." },
    { name = "Shuffle", reminder = "Shuffle your library (Randomize the order of all cards in your library.)", beginner = "Randomize your deck.", desc = "Randomize the order of cards in library." },
    { name = "Skulk", reminder = "Skulk (This creature can't be blocked by creatures with greater power.)", beginner = "Can only be blocked by creatures with equal or less power.", desc = "This creature can't be blocked by creatures with greater power." },
    { name = "Sneak", reminder = "Sneak [cost] (You may cast this spell for [cost] if you also return an unblocked attacking creature you control to its owner's hand during the declare blockers step.)", beginner = "Return an unblocked attacker to hand to cast this at a reduced cost.", desc = "You may cast this spell for (mana cost) if you also return an unblocked attacker you control to hand during the declare blockers step." },
    { name = "Solved", reminder = "Solved (A Case is solved when a specific condition is met, activating its bonus ability.)", beginner = "Status when a Case enchantment's condition is met - unlocks a bonus ability.", desc = "Condition met for a Case enchantment." },
    { name = "Soulbond", reminder = "Soulbond (You may pair this creature with another unpaired creature when either enters the battlefield. They remain paired for as long as you control both of them.)", beginner = "Pair with another creature - both gain shared abilities while paired.", desc = "You may pair this with another unpaired creature. Both gain abilities while paired." },
    { name = "Soulshift", reminder = "Soulshift N (When this permanent dies, you may return target Spirit card with mana value N or less from your graveyard to your hand.)", beginner = "When this dies, return a cheaper Spirit from your graveyard to hand.", desc = "When this dies, return Spirit card with lower mana value from graveyard to hand." },
    { name = "Space Sculptor", reminder = "Space Sculptor is an Unfinity mechanic that creates and modifies space sectors.", beginner = "A creature that creates space sectors in Unfinity (Un-set mechanic).", desc = "Creature creates space sectors (Unfinity mechanic)." },
    { name = "Spectacle", reminder = "Spectacle [cost] (You may cast this spell for its spectacle cost rather than its mana cost if an opponent lost life this turn.)", beginner = "Cast this cheaper if an opponent lost any life this turn.", desc = "You may cast this for Spectacle cost if an opponent lost life this turn." },
    { name = "Spell Mastery", reminder = "Spell mastery — [Effect] if there are two or more instant and/or sorcery cards in your graveyard.", beginner = "Active when you have 2+ instant/sorcery cards in your graveyard.", desc = "Ability word. Effect active if you have two or more instant and/or sorcery cards in your graveyard." },
    { name = "Splice", reminder = "Splice onto [quality] [cost] (As you cast a [quality] spell, you may reveal this card from your hand and pay its splice cost. If you do, add this card's effects to that spell.)", beginner = "Reveal this from your hand while casting an Arcane spell to add this effect to it.", desc = "Reveal this from hand, pay cost: Add this card's effects to target Arcane spell." },
    { name = "Split Second", reminder = "Split second (As long as this spell is on the stack, players can't cast spells or activate abilities that aren't mana abilities.)", beginner = "Once cast, this can't be responded to with other spells or abilities.", desc = "As long as this spell is on the stack, players can't cast spells or activate abilities." },
    { name = "Spree", reminder = "Spree (Choose one or more additional costs.)", beginner = "Choose and pay for one or more modes when casting.", desc = "Choose one or more modes. Pay additional costs for each mode." },
    { name = "Squad", reminder = "Squad [cost] (As an additional cost to cast this spell, you may pay [cost] any number of times. When this creature enters the battlefield, create that many tokens that are copies of it.)", beginner = "Pay extra when casting to create token copies when it enters.", desc = "You may pay extra cost any number of times. Create that many token copies." },
    { name = "Start Your Engines!", reminder = "Start your engines (If you have no speed counters, start with one. Then when an opponent loses life during your turn, add a speed counter. Max speed is 4.)", beginner = "Gain speed counters when opponents lose life, up to a maximum of 4.", desc = "If you have no speed, it starts at 1. It increases once on each of your turns when an opponent loses life. Max speed is 4." },
    { name = "Station", reminder = "Station is a specific type of Attraction card in Un-sets.", beginner = "A special type of Attraction card (Un-sets).", desc = "A specific type of Attraction card." },
    { name = "Storm", reminder = "Storm (When you cast this spell, copy it for each spell cast before it this turn. You may choose new targets for the copies.)", beginner = "Copy this spell for each other spell cast this turn.", desc = "When you cast this, copy it for each spell cast before it this turn." },
    { name = "Strive", reminder = "Strive — This spell costs [cost] more to cast for each target beyond the first.", beginner = "Pay extra to target additional creatures or players.", desc = "Ability word. Pay extra cost for each target beyond the first." },
    { name = "Stun", reminder = "Stun counters (If a permanent with a stun counter would become untapped, remove one from it instead.)", beginner = "Counter that must be removed instead of untapping.", desc = "Counter. If permanent would untap, remove a stun counter instead." },
    { name = "Sunburst", reminder = "Sunburst (This enters the battlefield with a +1/+1 counter or charge counter on it for each color of mana spent to cast it.)", beginner = "Gets counters based on how many different colors of mana you spent to cast it.", desc = "Enters with +1/+1 (or charge) counters for each color of mana spent to cast it." },
    { name = "Support", reminder = "Support N (Put a +1/+1 counter on each of up to N target creatures.)", beginner = "Put a +1/+1 counter on up to N other creatures.", desc = "Put a +1/+1 counter on each of up to N other target creatures." },
    { name = "Surge", reminder = "Surge [cost] (You may cast this spell for its surge cost if you or a teammate has cast another spell this turn.)", beginner = "Cast this cheaper if you or a teammate already cast a spell this turn.", desc = "You may cast for Surge cost if you or a teammate has cast a spell this turn." },
    { name = "Surveil", reminder = "Surveil N (Look at the top N cards of your library, then put any number of them into your graveyard and the rest on top of your library in any order.)", beginner = "Look at top N cards - mill some and keep others on top.", desc = "Look at top N cards. Put any number into graveyard, rest on top." },
    { name = "Survival", reminder = "Survival — At the beginning of your second main phase, if this creature is tapped, [effect].", beginner = "Trigger during your second main phase if this is tapped (usually from attacking).", desc = "At second main phase, if tapped, trigger effect." },
    { name = "Suspect", reminder = "Suspect (A suspected creature has menace and can't block.)", beginner = "Mark a creature as suspected - it gains menace but can't block.", desc = "Label a creature Suspected. It has Menace and can't block." },
    { name = "Suspend", reminder = "Suspend N—[cost] (Rather than cast this card from your hand, you may pay [cost] and exile it with N time counters on it. At the beginning of your upkeep, remove a time counter. When the last is removed, cast it without paying its mana cost.)", beginner = "Exile this with time counters - cast it for free after removing them all.", desc = "Exile with time counters. Remove one each upkeep. Cast free when last is removed." },
    { name = "Swampwalk", reminder = "Swampwalk (This creature can't be blocked as long as defending player controls a Swamp.)", beginner = "Can't be blocked if your opponent has a Swamp.", desc = "This creature is unblockable if defending player controls a Swamp." },
    { name = "Sweep", reminder = "Sweep — Return any number of [basic land type] you control to their owner's hand.", beginner = "Bounce your own lands to power up the effect.", desc = "Return any number of lands of specific type to hand for effect." },
    { name = "Tap/Untap", reminder = "Tap (Turn a card sideways to show it has been used). Untap (Turn a tapped card upright to show it's ready again).", beginner = "Tapping uses a permanent; untapping makes it ready again.", desc = "Turn card sideways (used) or upright (ready)." },
    { name = "Tempting Offer", reminder = "Tempting offer — Each opponent may [accept the offer]. For each opponent who does, [effect]. Then you also [effect].", beginner = "Opponents choose whether to accept a benefit - you get it too, stronger if more accept.", desc = "Ability word. Each opponent may accept an offer. You and those who accept get a benefit." },
    { name = "The Ring Tempts You", reminder = "The Ring tempts you (As the Ring tempts you for the first time, you get an emblem. Then choose a creature you control to be your Ring-bearer. Each time the Ring tempts you again, level up the emblem.)", beginner = "Get an emblem and designate a Ring-bearer that gains escalating bonuses.", desc = "Emblem gains ability. Choose a Ring-bearer." },
    { name = "Threshold", reminder = "Threshold — [Effect] if seven or more cards are in your graveyard.", beginner = "Active when you have 7+ cards in your graveyard.", desc = "Effect active if you have seven or more cards in your graveyard." },
    { name = "Ticket", reminder = "Ticket counters are a counter type on players. You can spend ticket counters to visit Attractions.", beginner = "Counters you spend to visit Attraction cards (Un-sets).", desc = "Counter on player. Spend them to visit Attractions." },
    { name = "Time", reminder = "Time counters are a counter type used for Vanishing, Suspend, and Fading mechanics.", beginner = "Counters that track how long until something happens (used by Suspend, Vanishing, Fading).", desc = "Counter used for Vanishing, Suspend, and Fading." },
    { name = "Time Travel", reminder = "Time travel (Choose a permanent you control with a time counter or counter on a player. Add or remove a time counter from it.)", beginner = "Add or remove a time counter from a permanent or player.", desc = "Add or remove a time counter from a permanent/player with one." },
    { name = "Totem Armor", reminder = "Totem armor (If enchanted permanent would be destroyed, instead remove all damage from it and destroy this Aura.)", beginner = "Saves the enchanted permanent once by destroying this Aura instead.", desc = "If enchanted permanent would be destroyed, remove all damage and destroy this Aura instead." },
    { name = "Toxic", reminder = "Toxic N (Players dealt combat damage by this creature also get N poison counters.)", beginner = "Gives poison counters equal to its toxic number when it deals combat damage.", desc = "Deals combat damage to players in the form of N poison counters." },
    { name = "Training", reminder = "Training (Whenever this creature attacks with another creature with greater power, put a +1/+1 counter on this creature.)", beginner = "Gets a +1/+1 counter when it attacks alongside a bigger creature.", desc = "Whenever this attacks with a creature of greater power, put a +1/+1 counter on this." },
    { name = "Trample", reminder = "Trample (This creature can deal excess combat damage to the player or planeswalker it's attacking.)", beginner = "Leftover damage after killing blockers carries through to the opponent.", desc = "Excess combat damage can be dealt to the defending player or planeswalker." },
    { name = "Transfigure", reminder = "Transfigure [cost] ([Cost], Sacrifice this creature: Search your library for a creature card with the same mana value as this creature, put that card onto the battlefield, then shuffle. Transfigure only as a sorcery.)", beginner = "Sacrifice this to tutor a creature with the same mana value directly onto the battlefield.", desc = "{Cost}, Sacrifice this: Search library for creature with same mana value and put onto battlefield." },
    { name = "Transform", reminder = "Transform (Turn this card to its other face.)", beginner = "Flip a double-faced card to its other side.", desc = "Turn a double-faced card to its other face." },
    { name = "Transmute", reminder = "Transmute [cost] ([Cost], Discard this card: Search your library for a card with the same mana value as this card, reveal it, put it into your hand, then shuffle. Transmute only as a sorcery.)", beginner = "Discard this to search for any card with the same mana value.", desc = "{Cost}, Discard this: Search library for card with same mana value." },
    { name = "Treasure", reminder = "Treasure tokens have '{T}, Sacrifice this artifact: Add one mana of any color.'", beginner = "An artifact token that sacrifices for one mana of any color.", desc = "Artifact Token. {T}, Sacrifice this: Add one mana of any color." },
    { name = "Tribute", reminder = "Tribute N (As this creature enters the battlefield, an opponent of your choice may put N +1/+1 counters on it.)", beginner = "Opponent chooses: make this bigger or trigger an alternative effect.", desc = "Opponent chooses: Put +1/+1 counters on this, or an alternative effect happens." },
    { name = "Typecycling", reminder = "[Type]cycling [cost] ([Cost], Discard this card: Search your library for a [type] card, reveal it, put it into your hand, then shuffle.)", beginner = "Discard this to search for a card of a specific type.", desc = "{Cost}, Discard this: Search for card of specific type." },
    { name = "Umbra Armor", reminder = "Umbra armor (Same as Totem armor: If enchanted permanent would be destroyed, instead remove all damage from it and destroy this Aura.)", beginner = "Alternative name for Totem Armor - protects enchanted permanent.", desc = "If enchanted permanent would be destroyed, remove all damage and destroy this Aura instead." },
    { name = "Undaunted", reminder = "Undaunted (This spell costs {1} less to cast for each opponent.)", beginner = "Costs less in multiplayer games based on number of opponents.", desc = "This spell costs {1} less to cast for each opponent." },
    { name = "Undergrowth", reminder = "Undergrowth — [Effect] for each creature card in your graveyard.", beginner = "Effect scales based on how many creatures are in your graveyard.", desc = "Effect based on number of creature cards in your graveyard." },
    { name = "Undying", reminder = "Undying (When this creature dies, if it had no +1/+1 counters on it, return it to the battlefield under its owner's control with a +1/+1 counter on it.)", beginner = "When this dies, it comes back once with a +1/+1 counter.", desc = "When this dies, if it had no +1/+1 counters, return it with a +1/+1 counter." },
    { name = "Unearth", reminder = "Unearth [cost] ([Cost]: Return this card from your graveyard to the battlefield. It gains haste. Exile it at the beginning of the next end step or if it would leave the battlefield. Unearth only as a sorcery.)", beginner = "Return this from graveyard for one turn with haste, then exile it.", desc = "{Cost}: Return from graveyard to battlefield. Haste. Exile at end of turn. Sorcery speed." },
    { name = "Unleash", reminder = "Unleash (You may have this creature enter the battlefield with a +1/+1 counter on it. It can't block as long as it has a +1/+1 counter on it.)", beginner = "Choose to enter with a +1/+1 counter but unable to block.", desc = "You may have this enter with a +1/+1 counter. It can't block as long as it has one." },
    { name = "Unstoppable", reminder = "Unstoppable (This creature assigns its combat damage as though it weren't blocked.)", beginner = "Deals full damage to opponent even when blocked.", desc = "All combat damage is dealt directly to the defending player." },
    { name = "Untap", reminder = "Untap (Turn a tapped permanent upright so it's ready to use again.)", beginner = "Readies a used permanent by turning it upright.", desc = "Turn tapped card back to upright position." },
    { name = "Valiant", reminder = "Valiant — Whenever this creature becomes the target of a spell or ability you control for the first time each turn, [effect].", beginner = "Triggers the first time you target this with your own spell or ability each turn.", desc = "Trigger the first time this creature is targeted by a spell or ability each turn." },
    { name = "Vanishing", reminder = "Vanishing N (This permanent enters the battlefield with N time counters on it. At the beginning of your upkeep, remove a time counter from it. When the last is removed, sacrifice it.)", beginner = "Enters with N counters - remove one each turn until they're gone, then sacrifice it.", desc = "Enters with time counters. Remove one each upkeep. Sacrifice when last is removed." },
    { name = "Vehicle", reminder = "Vehicle (Artifact subtype that becomes a creature when crewed. Use the Crew ability to turn it into a creature.)", beginner = "Artifact that becomes a creature when you use its crew ability.", desc = "Artifact subtype. Artifacts that can become creatures using Crew." },
    { name = "Venture into the Dungeon", reminder = "Venture into the dungeon (If you aren't in a dungeon, put a dungeon card you own from outside the game into the command zone. Move to its first room. Otherwise, advance to the next room or enter a new dungeon.)", beginner = "Progress through dungeon cards, gaining rewards as you complete rooms.", desc = "Enter first room of dungeon or move to next room." },
    { name = "Vigilance", reminder = "Vigilance (Attacking doesn't cause this creature to tap.)", beginner = "Doesn't tap when attacking - can attack and still block.", desc = "Attacking doesn't cause this creature to tap." },
    { name = "Visit", reminder = "Visit (Activate the visit ability of an Attraction you control.)", beginner = "Trigger an Attraction card's ability (Un-sets mechanic).", desc = "Trigger the ability of an Attraction." },
    { name = "Vivid", reminder = "Vivid — [Effect] based on the number of colors among permanents you control.", beginner = "Effect gets stronger based on how many different colors your permanents are.", desc = "Ability word. Effect scales based on the number of colors among permanents you control." },
    { name = "Void", reminder = "Void — This spell or ability has an enhanced or additional effect if a non-land permanent left the battlefield or a spell was warped this turn.", beginner = "Get a bonus effect if any non-land permanent left the battlefield (was destroyed, sacrificed, exiled, etc.) or a spell was warped this turn — by either player.", desc = "Ability word (Edge of Eternities, 2025). Provides enhanced or additional effects if a non-land permanent left the battlefield or a spell was warped this turn. Similar to Revolt — the condition is met regardless of who caused it. Instants/sorceries may gain upgraded 'instead' effects; permanents often have triggered abilities that check this condition at end of turn. Pairs naturally with the Warp mechanic from the same set." },
    { name = "Vorinclex (Phyrexian)", reminder = "If you would put one or more counters on a permanent or player, put twice that many instead. If an opponent would put one or more counters on a permanent or player, they put half that many instead, rounded down.", beginner = "Doubles your counters, halves opponents' counters.", desc = "Double counters you put on yours; halve counters opponents put on theirs." },
    { name = "Vote", reminder = "Vote (Players vote for one of the presented options, and the option with the most votes or tied for most votes wins.)", beginner = "All players vote on options - majority or tie wins.", desc = "Players choose an option for an effect." },
    { name = "Walker", reminder = "Walker tokens are 2/2 black Zombie creature tokens.", beginner = "A 2/2 black Zombie creature token.", desc = "Create a Walker token (2/2 black Zombie)." },
    { name = "Ward", reminder = "Ward [cost] (Whenever this permanent becomes the target of a spell or ability an opponent controls, counter it unless that player pays [cost].)", beginner = "Opponents must pay a cost to target this, or their spell/ability is countered.", desc = "Counter spell/ability targeting this unless opponent pays cost." },
    { name = "Warp", reminder = "Warp [cost] (You may cast this spell by paying [cost] rather than its mana cost. If you do, exile the permanent it becomes at the beginning of the next end step. You may cast it from exile on a later turn.)", beginner = "Pay an alternative cost to cast this spell instead of its normal mana cost. The trade-off: the card gets exiled when it's done instead of going to your graveyard.", desc = "Alternative casting mechanic. Warp [cost]: You may cast this spell by paying its warp cost rather than its mana cost. If you do, the permanent it becomes is exiled at the beginning of the next end step, becoming a 'warped card.' You may then cast it from exile on a later turn." },
    { name = "Waterbend", reminder = "Waterbend (You may pay generic mana costs by tapping untapped artifacts and/or creatures you control.)", beginner = "Tap your artifacts or creatures to pay for generic mana costs (convoke variant).", desc = "Pay generic mana costs by tapping untapped artifacts or creatures you control." },
    { name = "Web-slinging", reminder = "Web-slinging is an alternative casting cost mechanic from the Spider-Man set.", beginner = "Alternative casting cost from Spider-Man cards.", desc = "Alternative casting cost (Spider-Man mechanic)." },
    { name = "Will of the Council", reminder = "Will of the council — Starting with you, each player votes for [option A] or [option B]. [Effect] is determined by the votes.", beginner = "Players vote on options - effect determined by majority vote.", desc = "Ability word. Players vote for one of two or more options. Effect is determined by the vote." },
    { name = "Wither", reminder = "Wither (This deals damage to creatures in the form of -1/-1 counters.)", beginner = "Damage to creatures is dealt as -1/-1 counters instead of regular damage.", desc = "Deals damage to creatures in the form of -1/-1 counters." },
}

--------------------------------------------------
-- STATE
--------------------------------------------------

local currentIndex = 1
local filteredData = {}

--------------------------------------------------
-- LOAD
--------------------------------------------------

function onLoad()

    table.sort(keywordData,function(a,b)
        return a.name < b.name
    end)

    filteredData = {}

    for _,v in ipairs(keywordData) do
        table.insert(filteredData,v)
    end

    createSearchInput()
    drawPage()
end

--------------------------------------------------
-- SEARCH
--------------------------------------------------

function createSearchInput()

    self.createInput({
        input_function = "onSearch",
        function_owner = self,

        label = "Search Keyword...",
        alignment = 3,

        position = {0,0.2,-1.6},

        width = 1000,
        height = 150,
        font_size = 100,

        validation = 1,
    })

end

function onSearch(obj,color,input_text)

    filteredData = {}

    if input_text == "" then

        for _,v in ipairs(keywordData) do
            table.insert(filteredData,v)
        end

    else

        local search = string.lower(input_text)

        for _,v in ipairs(keywordData) do
            if string.find(string.lower(v.name),search) then
                table.insert(filteredData,v)
            end
        end

    end

    currentIndex = 1
    drawPage()

end

--------------------------------------------------
-- BOOK DISPLAY
--------------------------------------------------

function drawPage()

    self.clearButtons()

    if #filteredData == 0 then

        self.createButton({
            label="No Results",
            click_function="clickNone",

            position={0,0.1,0},

            width=0,
            height=0,
            font_size=150,

            font_color={1,1,1},
        })

        return
    end

    local data = filteredData[currentIndex]

    self.createButton({
        label=data.name,

        click_function="clickNone",

        position={0,0.1,-1.2},

        width=0,
        height=0,

        font_size=180,

        font_color={1,1,1},
    })

    self.createButton({

        label=wrapText(data.reminder,40),

        click_function="clickNone",

        position={0,0.1,-0.1},

        width=0,
        height=0,

        font_size=90,

        font_color={0.85,0.85,0.85},

    })

    self.createButton({

        label=wrapText(data.beginner,40),

        click_function="clickNone",

        position={0,0.1,1.1},

        width=0,
        height=0,

        font_size=90,

        font_color={0.66,1,0.66},

    })

    if currentIndex > 1 then

        self.createButton({

            label="<",

            click_function="clickPrev",
            function_owner=self,

            position={-0.9,0.1,1.8},

            width=250,
            height=200,

            font_size=100,

            color={1,1,1},
            font_color={0,0,0},

        })

    end

    

    if currentIndex < #filteredData then

        self.createButton({

            label=">",

            click_function="clickNext",
            function_owner=self,

            position={0.9,0.1,1.8},

            width=250,
            height=200,

            font_size=100,

            color={1,1,1},
            font_color={0,0,0},

        })

    end

    self.createButton({

        label=currentIndex.." / "..#filteredData,

        click_function="clickNone",

        position={0,0.1,1.8},

        width=0,
        height=0,

        font_size=100,

        font_color={1,1,1},

    })

end

--------------------------------------------------
-- NAVIGATION
--------------------------------------------------

function clickNext()

    if currentIndex < #filteredData then
        currentIndex=currentIndex+1
        drawPage()
    end

end

function clickPrev()

    if currentIndex>1 then
        currentIndex=currentIndex-1
        drawPage()
    end

end



function clickNone()
end

function none()
end
