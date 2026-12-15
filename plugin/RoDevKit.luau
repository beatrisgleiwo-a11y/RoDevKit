-- Local Studio plugin. Read only, reports to Output.
local selection = game:GetService("Selection")
local editor = game:GetService("ScriptEditorService")
local toolbar = plugin:CreateToolbar("RoDevKit")
local button = toolbar:CreateButton("RoDevKitScan", "Review selected scripts in Output", "", "Scan selection")
button.ClickableWhenViewportHidden = true

button.Click:Connect(function()
    local seen = {}
    local total, findings, skipped = 0, 0, 0
    local function inspect(obj)
        if seen[obj] or not obj:IsA("LuaSourceContainer") then return end
        seen[obj] = true
        local ok, source = pcall(function() return editor:GetEditorSource(obj) end)
        if not ok then
            skipped += 1
            warn("Unable to read " .. obj:GetFullName())
            return
        end
        total += 1
        for n, line in ipairs(string.split(source, "\n")) do
            local code = line:gsub("%-%-.*$", "")
            local function report(message)
                findings += 1
                warn(("%s:%d %s"):format(obj:GetFullName(), n, message))
            end
            if (" " .. code):match("[^%w_%.:]wait%s*%(") then
                report("[P01] Review legacy wait()")
            end
            if code:match(":GetDescendants%s*%(") then
                report("[P02] Review traversal cost")
            end
        end
    end
    for _, obj in ipairs(selection:Get()) do
        inspect(obj)
        for _, child in ipairs(obj:GetDescendants()) do inspect(child) end
    end
    print(("RoDevKit | %d scripts | %d findings | %d skipped"):format(total, findings, skipped))
end)
