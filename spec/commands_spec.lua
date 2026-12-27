local addon = require("spec.helpers.addon")

-- The slash commands, the API and the set checks together, against a fake game.
describe("Commands and checks", function()
  local ns, env, enabled, printed, prompts, player, api

  local function run(command)
    env.SlashCmdList.ADDONLISTPLUS(command)
  end

  local function said(text)
    return table.concat(printed, "\n"):find(text, 1, true) ~= nil
  end

  before_each(function()
    enabled = { AddOnListPlus = true, Bagnon = true, DBM = true }
    printed, prompts, player = {}, {}, "Main"
    local installed = { "AddOnListPlus", "Bagnon", "DBM" }
    local frame = { RegisterEvent = function() end }
    function frame:SetScript(_, handler)
      self.fire = function(...)
        handler(self, ...)
      end
    end
    ns, env = addon.load({
      SlashCmdList = {},
      strtrim = function(text)
        return text:match("^%s*(.-)%s*$")
      end,
      UnitName = function()
        return player
      end,
      UnitGUID = function()
        return player
      end,
      UnitClass = function()
        return "Druid", "DRUID"
      end,
      InCombatLockdown = function()
        return false
      end,
      CreateFrame = function()
        return frame
      end,
      C_Timer = { After = function() end },
      C_AddOns = {
        EnableAddOn = function(name)
          enabled[name] = true
        end,
        DisableAddOn = function(name)
          enabled[name] = nil
        end,
        GetAddOnEnableState = function(name)
          return enabled[name] and 2 or 0
        end,
        SaveAddOns = function() end,
      },
    })
    ns.InitDB(nil)
    ns.Game.CharacterName = function()
      return player .. "-Dalaran"
    end
    ns.Game.Context = function()
      return setmetatable({ character = ns.Game.CharacterName() }, { __index = addon.ctx })
    end
    ns.Game.GuildPending = function()
      return false
    end
    ns.Print = function(message)
      printed[#printed + 1] = message
    end
    ns.Prompt = {
      Show = function(changes, noneApplies)
        prompts[#prompts + 1] = { key = ns.Sync.Key(changes), noneApplies = noneApplies }
      end,
      Hide = function() end,
      Summary = function()
        return ""
      end,
    }
    ns.AddonListUI = {
      ApplyEdits = function()
        ns.Events.Apply()
      end,
    }
    for _, file in ipairs({ "UI/API.lua", "UI/Events.lua", "UI/SlashCommands.lua" }) do
      local chunk = assert(loadfile(addon.root .. "/" .. file))
      setfenv(chunk, env)
      chunk("AddOnListPlus", ns)
    end
    api = env.AddOnListPlus
    ns.runtime.catalog = addon.catalog({ { installed[1] }, { installed[2] }, { installed[3] } })
    ns.runtime.running = { AddOnListPlus = true, Bagnon = true, DBM = true }
    ns.Sets.Seed(ns.db, installed, { AddOnListPlus = true, Bagnon = true })
    ns.Sets.Create(ns.db, "Raid tools").addons = { DBM = true }
    ns.frame = frame
  end)

  it("override a set for this character only", function()
    run("char off raid tools")
    assert.is_true(said("Raid tools is always off for Main."))
    assert.is_false(api.IsSetActive("Raid tools"))
    assert.is_nil(enabled.DBM)
    player = "Bank"
    assert.is_true(api.IsSetActive("Raid tools"))
    player = "Main"
    run("char reset Raid tools")
    assert.is_true(api.IsSetActive("Raid tools"))
    assert.is_true(enabled.DBM)
  end)

  it("switch a set for all characters and say when an override decides instead", function()
    run("all on,off Raid tools")
    assert.is_true(said("Raid tools is off for all characters."))
    assert.is_false(said("has an override"))
    run("char on Raid tools")
    run("all off Raid tools")
    assert.is_true(said("Main has an override"))
    assert.is_true(api.IsSetActive("Raid tools"))
  end)

  it("take the next step each time, and the first one when the current state isn't listed", function()
    local set = ns.Sets.FindByName(ns.db, "Raid tools")
    local states = {}
    local function press(command)
      run(command)
      states[#states + 1] = ns.Sets.Override(set, "Main-Dalaran") or "reset"
    end
    for _ = 1, 4 do
      press("char on, OFF ,reset Raid tools")
    end
    assert.are.same({ "on", "off", "reset", "on" }, states)
    states = {}
    press("char off Raid tools")
    press("char on,reset raid tools")
    press("char on,reset raid tools")
    press("char on Raid tools")
    press("char on Raid tools")
    assert.are.same({ "off", "on", "reset", "on", "on" }, states)
  end)

  it("change nothing with an unknown step, an incomplete command or an unknown set", function()
    run("char on,of Raid tools")
    assert.is_true(said("unknown step of, use on, off, reset."))
    run("all reset Raid tools")
    assert.is_true(said("unknown step reset, use on, off."))
    run("char on,off")
    run("char")
    assert.is_true(said("/alp opens the AddOn List"))
    run("char on,off Nope")
    assert.is_true(said("no set named Nope."))
    for _, set in ipairs(ns.db.sets) do
      assert.is_nil(set.overrides)
      assert.is_nil(set.disabled)
    end
  end)

  it("keep commas in a set's name", function()
    ns.Sets.Create(ns.db, "Raid, Mythic+")
    run("char off Raid, Mythic+")
    assert.is_false(api.IsSetActive("Raid, Mythic+"))
  end)

  it("change nothing the old way, and explain again after a reload but not after a login", function()
    run("toggle Raid tools")
    assert.is_true(api.IsSetActive("Raid tools"))
    assert.is_true(said("/alp all on,off Raid tools"))
    assert.is_true(said("/alp char on,reset Raid tools"))
    printed = {}
    ns.frame.fire("PLAYER_ENTERING_WORLD", false, true)
    assert.is_true(said("/alp all on,off Raid tools"))
    printed = {}
    ns.frame.fire("PLAYER_ENTERING_WORLD", false, true)
    assert.are.same({}, printed)
    run("off Raid tools")
    printed = {}
    ns.frame.fire("PLAYER_ENTERING_WORLD", true, false)
    ns.frame.fire("PLAYER_ENTERING_WORLD", false, true)
    assert.are.same({}, printed)
  end)

  it("ask about changes until they are declined, and again about others", function()
    api.SetOverride("Raid tools", false)
    ns.Events.Check(false)
    assert.are.equal(1, #prompts)
    assert.is_false(prompts[1].noneApplies)
    ns.runtime.declined[prompts[1].key] = true
    ns.Events.Check(false)
    assert.are.equal(1, #prompts)
    api.SetOverride("Default", false)
    ns.Events.Check(false)
    assert.are.equal(2, #prompts)
    assert.is_true(prompts[2].noneApplies)
  end)

  it("keep only the add-on itself when no set applies", function()
    api.SetOverride("Raid tools", false)
    api.SetOverride("Default", false)
    assert.are.same({ AddOnListPlus = true }, enabled)
  end)

  it("keep the running add-ons of a character that is no longer managed", function()
    api.SetOverride("Raid tools", false)
    assert.is_nil(enabled.DBM)
    ns.Events.StopManaging()
    assert.are.same({ AddOnListPlus = true, Bagnon = true, DBM = true }, enabled)
    ns.Events.Check(false)
    api.SetOverride("Default", false)
    assert.are.same({}, prompts)
    assert.is_true(enabled.Bagnon)
    ns.Events.SetManaged(true)
    assert.are.same({ AddOnListPlus = true }, enabled)
  end)

  it("leave the add-ons alone without any sets", function()
    ns.db.sets = {}
    ns.Events.Apply()
    ns.Events.Check(false)
    assert.are.same({ AddOnListPlus = true, Bagnon = true, DBM = true }, enabled)
    assert.are.same({}, prompts)
  end)
end)
