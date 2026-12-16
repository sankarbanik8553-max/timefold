--!strict
-- SwitchRules.luau
-- Pure character-switch rules (master prompt section 6). Server-authoritative:
-- CharacterService gathers the context and calls CanSwitch.

export type SwitchContext = {
	Target: string,
	Current: string,
	Unlocked: { [string]: boolean },
	KnownCharacters: { [string]: any },
	SwitchesUsed: number,
	MaxSwitches: number,
	AtCheckpoint: boolean,
}

local SwitchRules = {}

function SwitchRules.CanSwitch(ctx: SwitchContext): (boolean, string?)
	if ctx.KnownCharacters[ctx.Target] == nil then
		return false, "UnknownCharacter"
	end
	if not ctx.Unlocked[ctx.Target] then
		return false, "Locked"
	end
	if ctx.Target == ctx.Current then
		return false, "AlreadyActive"
	end
	if not ctx.AtCheckpoint then
		return false, "NotAtCheckpoint"
	end
	if ctx.SwitchesUsed >= ctx.MaxSwitches then
		return false, "LimitReached"
	end
	return true, nil
end

return SwitchRules
