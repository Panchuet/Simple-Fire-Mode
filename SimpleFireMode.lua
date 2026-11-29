behaviour("SimpleFireMode")

-- Keys:
--   startSemi             (bool)   : If true, the weapon starts in semi-auto instead of full-auto
--   switchCooldown        (float)  : Lockout time in seconds before you can switch modes again, best if you match the switch animation length
--   switchKeybind         (string) : Lowercase keybind of the key you want to use to switch modes
--   switchParameterName   (string) : Name of the animator trigger parameter to play on switch
--   selectorValues        (string) : Two space-separated integers for the selector lever position per mode e.g. "0 1" (mode 0 = auto, mode 1 = semi)
--   selectorParameterName (string) : Name of the animator integer parameter that holds the selector lever position

function SimpleFireMode:Start()
    local weapon = self.gameObject.GetComponent(Weapon)
    local dataContainer = self.gameObject.GetComponent(DataContainer)
    if not weapon or not dataContainer then return end

    self.weapon = weapon
    self.animator = self.gameObject.GetComponent(Animator)
    self.modeIndex = dataContainer.GetBool("startSemi") and 1 or 0
    self.switchCooldown = dataContainer.GetFloat("switchCooldown")
    self.switchKeybind = dataContainer.GetString("switchKeybind"):lower()

    self.selectorValues = {}
    for match in (dataContainer.GetString("selectorValues") .. " "):gmatch("(.-) ") do
        table.insert(self.selectorValues, tonumber(match))
    end

    if self.animator then
        self.switchParameter = Animator.StringToHash(dataContainer.GetString("switchParameterName"))
        self.selectorParameter = Animator.StringToHash(dataContainer.GetString("selectorParameterName"))
    end

    self.switchEndTime = nil
    self:ApplyMode()
end

function SimpleFireMode:Update()
    if not self.weapon then return end

    if self.switchEndTime and Time.time >= self.switchEndTime then
        self.switchEndTime = nil
        self.weapon.UnlockWeapon()
    end

    if not self.switchEndTime
        and not self.weapon.isReloading
        and self.weapon.user
        and self.weapon.user.isPlayer
        and Input.GetKeyDown(self.switchKeybind)
    then
        self:SwitchMode()
    end
end

function SimpleFireMode:OnEnable()
    if not self.animator then return end
    self.animator.SetInteger(self.selectorParameter, self.selectorValues[self.modeIndex + 1])
end

function SimpleFireMode:ApplyMode()
    self.weapon.isAuto = self.modeIndex == 0

    if self.animator then
        self.animator.SetInteger(self.selectorParameter, self.selectorValues[self.modeIndex + 1])
    end
end

function SimpleFireMode:SwitchMode()
    self.modeIndex = 1 - self.modeIndex
    self.switchEndTime = Time.time + self.switchCooldown
    self.weapon.LockWeapon()

    if self.animator then
        self.animator.SetTrigger(self.switchParameter)
    end

    self:ApplyMode()
end
