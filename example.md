# Vexto UI Library - Documentation

## Installation

```lua
local UI = loadstring(game:HttpGet("http://217.154.114.227:9828/raw/vexto-ui-library", true))()
```


```lua
local window = UI:CreateWindow({ Title = "My Script" })
```

### Add Tabs

```lua
local tab1 = window:AddTab("Features")
local tab2 = window:AddTab("Settings")
```

### Add Sections

```lua
local section = tab1:AddSection("Section Name", "Left")  -- "Left" or "Right"
```

```lua
section:AddToggle({
    Name = "Enable Feature",
    Default = false,
    ShowBind = false,
    Callback = function(value)
        print("Toggle:", value)
    end
})
```

### Slider

```lua
section:AddSlider({
    Name = "Walk Speed",
    Min = 16,
    Max = 500,
    Default = 16,
    Suffix = "",
    Callback = function(value)
        print("Slider:", value)
    end
})
```

### Button

```lua
section:AddButton({
    Name = "Click Me",
    Callback = function()
        print("Button clicked!")
    end
})
```

### Dropdown

```lua
section:AddDropdown({
    Name = "Select Option",
    Items = {"Option 1", "Option 2", "Option 3"},
    Default = "Option 1",
    Callback = function(value)
        print("Selected:", value)
    end
})
```

### TextBox

```lua
section:AddTextBox({
    Name = "Input",
    Placeholder = "Enter text...",
    ClearOnFocus = false
})
```

### Label

```lua
section:AddLabel({
    Text = "Static Label"
})

-- Auto-updating label
section:AddLabel({
    Text = "FPS: ...",
    AutoUpdate = function()
        return "FPS: " .. math.floor(1/game:GetService("RunService").Heartbeat:Wait())
    end,
    Interval = 1
})
```

## Notifications

```lua
window:Notify({
    Title = "Title",
    Text = "Message",
    Duration = 3
})
```
