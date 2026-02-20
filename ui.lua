-- ui.lua  (Synth UI Library - Purple Theme)

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")

local Library = {}
Library.__index = Library

local function safeParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local lp = Players.LocalPlayer
    if lp then
        local ok2, pg = pcall(function() return lp:WaitForChild("PlayerGui",3) end)
        if ok2 and pg then return pg end
    end
    return game:GetService("CoreGui")
end

local function new(cls, props, parent)
    local i = Instance.new(cls)
    for k,v in pairs(props or {}) do i[k]=v end
    if parent then i.Parent=parent end
    return i
end

local function corner(f,r) new("UICorner",{CornerRadius=UDim.new(0,r or 6)},f) end
local function stroke(f,c,t) new("UIStroke",{Color=c or Color3.fromRGB(60,40,80),Thickness=t or 1},f) end
local function pad(f,l,r,t,b)
    new("UIPadding",{
        PaddingLeft=UDim.new(0,l or 0),PaddingRight=UDim.new(0,r or 0),
        PaddingTop=UDim.new(0,t or 0),PaddingBottom=UDim.new(0,b or 0),
    },f)
end

local function onClick(btn,fn)
    btn.MouseButton1Down:Connect(fn)
end

local function setTextAlpha(obj, a)
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        obj.TextTransparency = a
    end
end

local function setDescendantAlpha(root, a)
    for _,d in ipairs(root:GetDescendants()) do
        if d:IsA("UIStroke") then
            d.Transparency = a
        elseif d:IsA("Frame") then
            d.BackgroundTransparency = a
        elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
            d.ImageTransparency = a
        else
            setTextAlpha(d, a)
        end
    end
end

-- Dark/Grey + Purple accent theme
local C = {
    bg       = Color3.fromRGB(10,10,12),
    topbar   = Color3.fromRGB(16,16,20),
    sidebar  = Color3.fromRGB(13,13,16),
    section  = Color3.fromRGB(18,18,22),
    panel    = Color3.fromRGB(22,22,28),
    border   = Color3.fromRGB(50,50,65),
    text     = Color3.fromRGB(220,220,230),
    muted    = Color3.fromRGB(120,115,135),
    accent   = Color3.fromRGB(170,100,255),
    accent2  = Color3.fromRGB(120,60,200),
    sliderBg = Color3.fromRGB(28,28,35),
    sliderFg = Color3.fromRGB(160,90,240),
    input    = Color3.fromRGB(16,16,20),
    dropdown = Color3.fromRGB(16,16,20),
    dropItem = Color3.fromRGB(22,22,28),
    btn      = Color3.fromRGB(22,22,28),
    btnHov   = Color3.fromRGB(40,35,55),
    toggleOn = Color3.fromRGB(160,90,240),
    toggleOff= Color3.fromRGB(30,30,38),
    picker   = Color3.fromRGB(16,16,20),
}

local function getScale()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
    if vp.X < 500 then return 0.60 elseif vp.X < 900 then return 0.80 else return 1.0 end
end
local function sc(base,s) return math.floor(base*s+0.5) end

local function makeDraggable(handle,frame)
    local drag,sP,oP=false,nil,nil
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
            drag=true; sP=inp.Position; oP=frame.Position
        end
    end)
    handle.InputChanged:Connect(function(inp)
        if not drag then return end
        if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
            local d=inp.Position-sP
            frame.Position=UDim2.new(oP.X.Scale,oP.X.Offset+d.X,oP.Y.Scale,oP.Y.Offset+d.Y)
        end
    end)
    handle.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then drag=false end
    end)
end

-- ══════════════════════════════════════════════════════════════
-- CreateWindow
-- ══════════════════════════════════════════════════════════════
function Library:CreateWindow(cfg)
    cfg=cfg or {}
    local title=cfg.Title or "Synth"
    local s=getScale()
    local W,H,TH,SW=sc(760,s),sc(540,s),sc(44,s),sc(155,s)

    local gui=new("ScreenGui",{
        Name="SynthUI",ResetOnSpawn=false,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,
    },safeParent())

    local root=new("Frame",{
        Name="Root",Size=UDim2.fromOffset(W,H),
        Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true,
    },gui)
    corner(root,8); stroke(root,C.border,1)

    local topbar=new("Frame",{
        Name="TopBar",Size=UDim2.new(1,0,0,TH),
        BackgroundColor3=C.topbar,BorderSizePixel=0,
    },root)
    corner(topbar,8)
    new("Frame",{Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,1,-10),BackgroundColor3=C.topbar,BorderSizePixel=0},topbar)
    new("Frame",{BackgroundColor3=C.border,BorderSizePixel=0,Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,0)},topbar)
    new("TextLabel",{
        BackgroundTransparency=1,
        Size=UDim2.new(1,-(SW+sc(24,s)),1,0),
        Position=UDim2.fromOffset(SW+sc(12,s),0),
        Font=Enum.Font.GothamBold,
        Text=title,TextSize=sc(20,s),TextXAlignment=Enum.TextXAlignment.Left,
        TextColor3=C.accent,
    },topbar)
    makeDraggable(topbar,root)

    local sidebar=new("ScrollingFrame",{
        Name="Sidebar",Size=UDim2.new(0,SW,1,-TH),Position=UDim2.fromOffset(0,TH),
        BackgroundColor3=C.sidebar,BorderSizePixel=0,
        ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ClipsDescendants=true,
    },root)
    new("Frame",{BackgroundColor3=C.border,BorderSizePixel=0,Size=UDim2.new(0,1,1,0),Position=UDim2.new(1,0,0,0)},sidebar)

    local tabList=new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},sidebar)
    new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,sc(2,s))},tabList)
    pad(tabList,sc(6,s),sc(6,s),0,sc(4,s))

    local pagesArea=new("ScrollingFrame",{
        Name="Pages",Size=UDim2.new(1,-(SW+sc(2,s)),1,-TH),
        Position=UDim2.fromOffset(SW+sc(2,s),TH),BackgroundTransparency=1,
        ClipsDescendants=true,ScrollBarThickness=sc(3,s),
        ScrollBarImageColor3=C.border,
        CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        BorderSizePixel=0,
    },root)

    -- Open/Close button: plain text, top-right of screen, no symbols
    local closeSz=sc(38,s)
    local closeBtn=new("TextButton",{
        Name="CloseBtn",
        Size=UDim2.fromOffset(closeSz,closeSz),
        AnchorPoint=Vector2.new(1,0),
        Position=UDim2.new(1,-sc(8,s),0,sc(8,s)),
        BackgroundColor3=C.panel,
        Text="UI",Font=Enum.Font.GothamBold,
        TextSize=sc(12,s),TextColor3=C.accent,
        AutoButtonColor=false,ZIndex=100,BorderSizePixel=0,
    },gui)
    corner(closeBtn,6); stroke(closeBtn,C.border,1)

    local uiOpen=true
    onClick(closeBtn,function()
        uiOpen=not uiOpen
        root.Visible=uiOpen
        closeBtn.TextColor3=uiOpen and C.accent or C.muted
    end)

    -- Notifications (toasts)
    local notifW = sc(280,s)
    local notifHost=new("Frame",{
        Name="Notifications",
        BackgroundTransparency=1,
        AnchorPoint=Vector2.new(1,0),
        Position=UDim2.new(1,-sc(8,s),0,sc(54,s)),
        Size=UDim2.fromOffset(notifW,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        ZIndex=200,
        ClipsDescendants=false,
    },gui)
    local notifList=new("UIListLayout",{
        FillDirection=Enum.FillDirection.Vertical,
        SortOrder=Enum.SortOrder.LayoutOrder,
        Padding=UDim.new(0,sc(8,s)),
        HorizontalAlignment=Enum.HorizontalAlignment.Right,
        VerticalAlignment=Enum.VerticalAlignment.Top,
    },notifHost)

    local win=setmetatable({
        _gui=gui,_root=root,_tabList=tabList,_pages=pagesArea,
        _tabs={},_active=nil,_s=s,
        _title=title,
        _notifyHost=notifHost,
        _notifyList=notifList,
        _notifyEnabled=true,
        _notifySeq=0,
    },Library)
    return win
end

function Library:SetNotificationsEnabled(v)
    self._notifyEnabled = (v == true)
end

function Library:Notify(opts)
    if not self._notifyHost then return end
    if self._notifyEnabled == false then return end

    opts = opts or {}
    local text = tostring(opts.Text or opts.Message or "")
    if text == "" then return end

    local s = self._s or 1
    local duration = tonumber(opts.Duration) or 3
    duration = math.max(0, duration)
    local title = tostring(opts.Title or self._title or "Synth")

    self._notifySeq = (self._notifySeq or 0) + 1
    local seq = self._notifySeq

    local toast=new("TextButton",{
        Name="Toast"..tostring(seq),
        BackgroundColor3=C.panel,
        BackgroundTransparency=1,
        BorderSizePixel=0,
        AutoButtonColor=false,
        Text="",
        ZIndex=201,
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        LayoutOrder=seq,
    },self._notifyHost)
    corner(toast,6)
    local st = new("UIStroke",{Color=C.border,Thickness=1,Transparency=1},toast)
    pad(toast,sc(10,s),sc(10,s),sc(8,s),sc(8,s))

    local tLbl=new("TextLabel",{
        BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,sc(16,s)),
        Font=Enum.Font.GothamBold,
        Text=title,
        TextSize=sc(12,s),
        TextXAlignment=Enum.TextXAlignment.Left,
        TextColor3=C.accent,
        TextTransparency=1,
        ZIndex=202,
    },toast)

    local bLbl=new("TextLabel",{
        BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        Position=UDim2.fromOffset(0,sc(18,s)),
        Font=Enum.Font.Gotham,
        Text=text,
        TextSize=sc(12,s),
        TextWrapped=true,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Top,
        TextColor3=C.text,
        TextTransparency=1,
        ZIndex=202,
    },toast)

    local barBg=new("Frame",{
        BackgroundColor3=C.border,
        BackgroundTransparency=0.55,
        BorderSizePixel=0,
        AnchorPoint=Vector2.new(0,1),
        Position=UDim2.new(0,0,1,0),
        Size=UDim2.new(1,0,0,sc(2,s)),
        ZIndex=202,
    },toast)
    local bar=new("Frame",{
        BackgroundColor3=C.accent,
        BorderSizePixel=0,
        Size=UDim2.new(1,0,1,0),
        ZIndex=203,
    },barBg)

    local closing = false
    local function close()
        if closing then return end
        closing = true
        local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(toast, ti, {BackgroundTransparency=1}):Play()
        TweenService:Create(st, ti, {Transparency=1}):Play()
        TweenService:Create(tLbl, ti, {TextTransparency=1}):Play()
        TweenService:Create(bLbl, ti, {TextTransparency=1}):Play()
        task.delay(0.2, function()
            if toast then toast:Destroy() end
        end)
    end

    toast.MouseButton1Click:Connect(close)

    -- Fade in
    local tiIn = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(toast, tiIn, {BackgroundTransparency=0}):Play()
    TweenService:Create(st, tiIn, {Transparency=0}):Play()
    TweenService:Create(tLbl, tiIn, {TextTransparency=0}):Play()
    TweenService:Create(bLbl, tiIn, {TextTransparency=0}):Play()

    -- Progress + auto close
    if duration > 0 then
        TweenService:Create(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size=UDim2.new(0,0,1,0)}):Play()
        task.delay(duration, close)
    else
        barBg.Visible = false
    end
end

function Library:Destroy() if self._gui then self._gui:Destroy() end end

-- ══════════════════════════════════════════════════════════════
-- AddTab
-- ══════════════════════════════════════════════════════════════
function Library:AddTab(name)
    name=tostring(name or "Tab")
    local s=self._s; local idx=#self._tabs+1; local win=self

    local btn=new("TextButton",{
        Name=name.."Tab",BackgroundColor3=C.panel,BackgroundTransparency=0.85,
        Size=UDim2.new(1,0,0,sc(36,s)),Font=Enum.Font.GothamMedium,
        Text=name:upper(),TextSize=sc(11,s),TextXAlignment=Enum.TextXAlignment.Left,
        TextColor3=C.muted,AutoButtonColor=false,LayoutOrder=idx,
    },self._tabList)
    corner(btn,5); pad(btn,sc(12,s),0,0,0)

    local page=new("Frame",{
        Name=name.."Page",BackgroundTransparency=1,
        Size=UDim2.fromScale(1,1),Visible=false,
    },self._pages)

    local cols=new("Frame",{BackgroundTransparency=1,
        Size=UDim2.new(1,-sc(16,s),0,0),Position=UDim2.fromOffset(sc(8,s),sc(2,s)),
        AutomaticSize=Enum.AutomaticSize.Y},page)

    local leftCol=new("Frame",{Name="Left",BackgroundTransparency=1,
        Size=UDim2.new(0.5,-sc(6,s),0,0),AutomaticSize=Enum.AutomaticSize.Y},cols)
    new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,
        SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,sc(10,s))},leftCol)

    local rightCol=new("Frame",{Name="Right",BackgroundTransparency=1,
        AnchorPoint=Vector2.new(1,0),Size=UDim2.new(0.5,-sc(6,s),0,0),
        Position=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},cols)
    new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,
        SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,sc(10,s))},rightCol)

    local tab={Name=name,Button=btn,Page=page,Left=leftCol,Right=rightCol,Window=win}

    function tab:Select()
        for _,t in ipairs(win._tabs) do
            local a=(t==self)
            t.Page.Visible=a
            TweenService:Create(t.Button,TweenInfo.new(0.15),{
                TextColor3=a and C.accent or C.muted,
                BackgroundTransparency=a and 0.55 or 0.85,
            }):Play()
        end
        win._active=self
    end

    -- ── AddSection ──────────────────────────────────────────────
    function tab:AddSection(sTitle,side)
        local col=(side=="Right" or side=="right") and rightCol or leftCol

        local sec=new("Frame",{BackgroundColor3=C.section,BorderSizePixel=0,
            Size=UDim2.new(1,0,0,sc(40,s)),AutomaticSize=Enum.AutomaticSize.Y},col)
        corner(sec,6); stroke(sec,C.border,1)

        local hdr=new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,sc(30,s))},sec)
        new("TextLabel",{BackgroundTransparency=1,
            Size=UDim2.new(1,-sc(16,s),1,0),Position=UDim2.fromOffset(sc(10,s),0),
            Font=Enum.Font.GothamBold,Text=tostring(sTitle or "Section"),
            TextSize=sc(11,s),TextXAlignment=Enum.TextXAlignment.Left,
            TextColor3=C.text},hdr)

        new("Frame",{BackgroundColor3=C.border,BorderSizePixel=0,
            Size=UDim2.new(1,-sc(16,s),0,1),Position=UDim2.fromOffset(sc(8,s),sc(30,s))},sec)

        local cont=new("Frame",{Name="Container",BackgroundTransparency=1,
            Size=UDim2.new(1,-sc(16,s),0,0),Position=UDim2.fromOffset(sc(8,s),sc(36,s)),
            AutomaticSize=Enum.AutomaticSize.Y},sec)
        new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,
            SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,sc(6,s))},cont)
        pad(cont,0,0,sc(4,s),sc(8,s))

        local api={_cont=cont,_s=s}

        -- Toggle
        function api:AddToggle(opts)
            opts=opts or {}
            local lbl=tostring(opts.Name or "Toggle")
            local state=opts.Default==true
            local showBind=opts.ShowBind==true
            local cb=opts.Callback

            local row=new("Frame",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(26,s)),LayoutOrder=#cont:GetChildren()},cont)

            local bsz=sc(20,s)
            local box=new("TextButton",{
                BackgroundColor3=state and C.toggleOn or C.toggleOff,
                BorderSizePixel=0,Size=UDim2.fromOffset(bsz,bsz),
                Position=UDim2.fromOffset(0,sc((26-bsz)/2,s)),
                Text="",AutoButtonColor=false,
            },row)
            corner(box,4); stroke(box,C.border,1)

            new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,-(bsz+sc(8,s)+(showBind and sc(66,s) or 0)),1,0),
                Position=UDim2.fromOffset(bsz+sc(7,s),0),
                Font=Enum.Font.Gotham,Text=lbl,TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.text},row)

            local boundKey,waitBind=nil,false
            if showBind then
                local bb=new("TextButton",{BackgroundColor3=C.panel,BorderSizePixel=0,
                    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),
                    Size=UDim2.fromOffset(sc(60,s),sc(20,s)),Text="",AutoButtonColor=false},row)
                corner(bb,4); stroke(bb,C.border,1)
                local bl=new("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),
                    Font=Enum.Font.Gotham,Text="NONE",TextSize=sc(11,s),TextColor3=C.muted},bb)
                onClick(bb,function() waitBind=true; bl.Text="..."; bl.TextColor3=C.text end)
                UserInputService.InputBegan:Connect(function(inp,gp)
                    if gp then return end
                    if waitBind and inp.KeyCode~=Enum.KeyCode.Unknown then
                        boundKey=inp.KeyCode
                        bl.Text=inp.KeyCode.Name:upper()
                        bl.TextColor3=C.muted; waitBind=false
                    end
                    if boundKey and inp.KeyCode==boundKey then
                        state=not state
                        TweenService:Create(box,TweenInfo.new(0.1),{BackgroundColor3=state and C.toggleOn or C.toggleOff}):Play()
                        if typeof(cb)=="function" then task.spawn(cb,state) end
                    end
                end)
            end

            local function setState(v)
                state=v==true
                TweenService:Create(box,TweenInfo.new(0.1),{BackgroundColor3=state and C.toggleOn or C.toggleOff}):Play()
                if typeof(cb)=="function" then task.spawn(cb,state) end
            end
            onClick(box,function() setState(not state) end)

            local t={}
            function t:Set(v) setState(v) end
            function t:Get() return state end
            return t
        end

        -- Slider: instant snap, no tween on fill
        function api:AddSlider(opts)
            opts=opts or {}
            local lbl=tostring(opts.Name or "Slider")
            local min,max=opts.Min or 0,opts.Max or 100
            local val=math.clamp(opts.Default or min,min,max)
            local suffix=opts.Suffix or ""
            local cb=opts.Callback

            local row=new("Frame",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(40,s)),LayoutOrder=#cont:GetChildren()},cont)

            new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,-sc(54,s),0,sc(16,s)),Font=Enum.Font.Gotham,
                Text=lbl,TextSize=sc(12,s),TextXAlignment=Enum.TextXAlignment.Left,
                TextColor3=C.text},row)

            local vLbl=new("TextLabel",{BackgroundTransparency=1,
                AnchorPoint=Vector2.new(1,0),Size=UDim2.fromOffset(sc(52,s),sc(16,s)),
                Position=UDim2.new(1,0,0,0),Font=Enum.Font.GothamMedium,
                Text=tostring(math.floor(val))..suffix,TextSize=sc(11,s),
                TextXAlignment=Enum.TextXAlignment.Right,TextColor3=C.accent},row)

            local track=new("TextButton",{BackgroundColor3=C.sliderBg,BorderSizePixel=0,
                Size=UDim2.new(1,0,0,sc(8,s)),Position=UDim2.fromOffset(0,sc(24,s)),
                AutoButtonColor=false,Text=""},row)
            corner(track,4); stroke(track,C.border,1)

            local pct0=(val-min)/(max-min)
            local fill=new("Frame",{BackgroundColor3=C.sliderFg,BorderSizePixel=0,
                Size=UDim2.new(pct0,0,1,0)},track)
            corner(fill,4)

            -- small round end cap (no drag circle, just a visual tip)
            local cap=new("Frame",{BackgroundColor3=C.accent,BorderSizePixel=0,
                AnchorPoint=Vector2.new(0.5,0.5),
                Size=UDim2.fromOffset(sc(12,s),sc(12,s)),
                Position=UDim2.new(pct0,0,0.5,0)},track)
            corner(cap,sc(12,s))

            local dragging=false
            local function updateVal(absX)
                local pct=math.clamp((absX-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
                val=min+(max-min)*pct
                local r=math.floor(val+0.5)
                vLbl.Text=tostring(r)..suffix
                -- instant, no tween
                fill.Size=UDim2.new(pct,0,1,0)
                cap.Position=UDim2.new(pct,0,0.5,0)
                if typeof(cb)=="function" then task.spawn(cb,r) end
            end

            track.InputBegan:Connect(function(inp)
                if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                    dragging=true; updateVal(inp.Position.X)
                end
            end)
            track.InputChanged:Connect(function(inp)
                if not dragging then return end
                if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
                    updateVal(inp.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if not dragging then return end
                if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
                    updateVal(inp.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                    dragging=false
                end
            end)

            local a={}
            function a:Set(v)
                val=math.clamp(v,min,max)
                local pct=(val-min)/(max-min)
                vLbl.Text=tostring(math.floor(val+0.5))..suffix
                fill.Size=UDim2.new(pct,0,1,0)
                cap.Position=UDim2.new(pct,0,0.5,0)
            end
            function a:Get() return math.floor(val+0.5) end
            return a
        end

        -- Button
        function api:AddButton(opts)
            opts=opts or {}
            local lbl=tostring(opts.Name or "Button")
            local cb=opts.Callback

            local btn2=new("TextButton",{BackgroundColor3=C.btn,BorderSizePixel=0,
                Size=UDim2.new(1,0,0,sc(28,s)),Font=Enum.Font.GothamMedium,
                Text=lbl,TextSize=sc(12,s),TextColor3=C.text,AutoButtonColor=false,
                LayoutOrder=#cont:GetChildren()},cont)
            corner(btn2,5); stroke(btn2,C.border,1)

            onClick(btn2,function()
                TweenService:Create(btn2,TweenInfo.new(0.08),{BackgroundColor3=C.btnHov}):Play()
                task.delay(0.18,function()
                    TweenService:Create(btn2,TweenInfo.new(0.12),{BackgroundColor3=C.btn}):Play()
                end)
                if typeof(cb)=="function" then task.spawn(cb) end
            end)

            local a={}; function a:SetText(t) btn2.Text=t end; return a
        end

        -- TextBox
        function api:AddTextBox(opts)
            opts=opts or {}
            local lbl=tostring(opts.Name or "Input")
            local ph=tostring(opts.Placeholder or "Enter text...")
            local cb=opts.Callback

            local row=new("Frame",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(46,s)),LayoutOrder=#cont:GetChildren()},cont)

            new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,sc(16,s)),
                Font=Enum.Font.Gotham,Text=lbl,TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.text},row)

            local box2=new("TextBox",{BackgroundColor3=C.input,BorderSizePixel=0,
                Size=UDim2.new(1,0,0,sc(26,s)),Position=UDim2.fromOffset(0,sc(18,s)),
                Font=Enum.Font.Gotham,PlaceholderText=ph,PlaceholderColor3=C.muted,
                Text=opts.Default or "",TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.text,
                ClearTextOnFocus=opts.ClearOnFocus~=false},row)
            corner(box2,4); stroke(box2,C.border,1); pad(box2,sc(8,s),sc(8,s),0,0)

            box2.FocusLost:Connect(function(enter)
                if enter and typeof(cb)=="function" then task.spawn(cb,box2.Text) end
            end)

            local a={}
            function a:Get() return box2.Text end
            function a:Set(t) box2.Text=t end
            return a
        end

        -- Label
        function api:AddLabel(opts)
            opts=opts or {}
            local lbl=new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(18,s)),Font=Enum.Font.Gotham,
                Text=tostring(opts.Text or ""),TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.muted,
                LayoutOrder=#cont:GetChildren()},cont)

            local conn
            if typeof(opts.AutoUpdate)=="function" then
                local elapsed,interval=0,opts.Interval or 1
                conn=RunService.Heartbeat:Connect(function(dt)
                    elapsed=elapsed+dt
                    if elapsed>=interval then elapsed=0
                        local ok,res=pcall(opts.AutoUpdate)
                        if ok then lbl.Text=tostring(res) end
                    end
                end)
            end

            local a={}
            function a:Set(t) lbl.Text=t end
            function a:Get() return lbl.Text end
            function a:StopAutoUpdate() if conn then conn:Disconnect() end end
            return a
        end

        -- Dropdown: click-only selection (no auto-pick while scrolling)
        function api:AddDropdown(opts)
            opts=opts or {}
            local lbl=tostring(opts.Name or "Dropdown")
            local items=opts.Items or {}
            local cb=opts.Callback
            local autoR=opts.AutoRefresh
            local sel=opts.Default or (items[1] or "None")

            local wrapper=new("Frame",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(46,s)),
                AutomaticSize=Enum.AutomaticSize.Y,
                ClipsDescendants=false,
                LayoutOrder=#cont:GetChildren(),ZIndex=5},cont)

            new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0,sc(16,s)),
                Font=Enum.Font.Gotham,Text=lbl,TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.text,ZIndex=5},wrapper)

            -- dropdown field (older look: grey, no purple backgrounds)
            local db=new("TextButton",{BackgroundColor3=C.panel,BorderSizePixel=0,
                Position=UDim2.fromOffset(0,sc(18,s)),
                Size=UDim2.new(1,0,0,sc(26,s)),Font=Enum.Font.Gotham,
                Text=tostring(sel),TextSize=sc(12,s),
                TextXAlignment=Enum.TextXAlignment.Left,
                TextColor3=C.text,AutoButtonColor=false,ZIndex=5,ClipsDescendants=false},wrapper)
            corner(db,4); stroke(db,C.border,1)
            pad(db,sc(8,s),sc(28,s),0,0)

            -- up/down arrows (text)
            local arrows=new("Frame",{BackgroundTransparency=1,
                AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-sc(6,s),0.5,0),
                Size=UDim2.fromOffset(sc(16,s),sc(18,s)),ZIndex=6},db)
            local arrowUp=new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0.5,0),Position=UDim2.new(0,0,0,-1),
                Font=Enum.Font.Gotham,Text="˄",TextSize=sc(12,s),
                TextColor3=C.muted,ZIndex=7,TextXAlignment=Enum.TextXAlignment.Center},arrows)
            local arrowDown=new("TextLabel",{BackgroundTransparency=1,
                Size=UDim2.new(1,0,0.5,0),Position=UDim2.new(0,0,0.5,-1),
                Font=Enum.Font.Gotham,Text="˅",TextSize=sc(12,s),
                TextColor3=C.muted,ZIndex=7,TextXAlignment=Enum.TextXAlignment.Center},arrows)

            local MAX_VIS=5
            local itemH=sc(26,s)
            local listScroll=new("ScrollingFrame",{
                BackgroundColor3=C.input,BorderSizePixel=0,
                Position=UDim2.new(0,0,0,sc(18+28,s)),
                Size=UDim2.new(1,0,0,0),
                Visible=false,ZIndex=10,ClipsDescendants=true,
                ScrollBarThickness=sc(3,s),
                ScrollBarImageColor3=C.border,
                CanvasSize=UDim2.new(0,0,0,0),
                AutomaticCanvasSize=Enum.AutomaticSize.Y,
            },wrapper)
            corner(listScroll,4); stroke(listScroll,C.border,1)

            local ll=new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,
                SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,1)},listScroll)
            pad(listScroll,0,0,sc(2,s),sc(2,s))

            local open=false

            local function buildList(arr)
                for _,ch in ipairs(listScroll:GetChildren()) do
                    if ch:IsA("GuiObject") then ch:Destroy() end
                end
                for i,item in ipairs(arr) do
                    local ib=new("TextButton",{
                        BackgroundColor3=item==sel and C.btnHov or C.dropItem,
                        BackgroundTransparency=0,
                        BorderSizePixel=0,Size=UDim2.new(1,0,0,itemH),
                        Font=Enum.Font.Gotham,
                        Text=tostring(item),TextSize=sc(12,s),
                        TextXAlignment=Enum.TextXAlignment.Left,
                        TextColor3=C.text,
                        AutoButtonColor=false,ZIndex=11,LayoutOrder=i},listScroll)
                    pad(ib,sc(8,s),0,0,0)
                    -- Click-only select (matches sev.lua behavior)
                    ib.MouseButton1Click:Connect(function()
                        sel=item
                        db.Text=tostring(sel)
                        open=false
                        TweenService:Create(listScroll,TweenInfo.new(0.12),{Size=UDim2.new(1,0,0,0)}):Play()
                        task.delay(0.14,function() listScroll.Visible=false end)
                        if typeof(cb)=="function" then task.spawn(cb,sel) end
                        buildList(arr)
                    end)
                end
                if open then
                    task.defer(function()
                        local h2=math.min(ll.AbsoluteContentSize.Y,itemH*MAX_VIS+sc(4,s))
                        listScroll.Size=UDim2.new(1,0,0,h2)
                    end)
                end
            end

            local function toggleDrop()
                open=not open
                listScroll.Visible=true
                arrowUp.TextColor3=open and C.text or C.muted
                arrowDown.TextColor3=C.muted
                task.defer(function()
                    local h2=open and math.min(ll.AbsoluteContentSize.Y,itemH*MAX_VIS+sc(4,s)) or 0
                    TweenService:Create(listScroll,TweenInfo.new(0.15,Enum.EasingStyle.Quad),
                        {Size=UDim2.new(1,0,0,h2)}):Play()
                    if not open then task.delay(0.17,function() listScroll.Visible=false end) end
                end)
            end
            onClick(db,toggleDrop)
            buildList(items)

            if typeof(autoR)=="function" then
                task.spawn(function()
                    while task.wait(1) do
                        local ok,ni=pcall(autoR)
                        if ok and typeof(ni)=="table" then items=ni; buildList(items) end
                    end
                end)
            end

            local a={}
            function a:Get() return sel end
            function a:Set(v) sel=v; db.Text=tostring(v); buildList(items) end
            function a:SetItems(t) items=t; buildList(items) end
            return a
        end

        return api
    end -- AddSection

    onClick(btn,function() tab:Select() end)
    table.insert(win._tabs,tab)
    if not win._active then tab:Select() end
    return tab
end

return Library
