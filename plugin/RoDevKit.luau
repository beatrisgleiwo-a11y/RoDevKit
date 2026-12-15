-- RoDevKit | local, read-only review
local editor = game:GetService("ScriptEditorService")
local selection = game:GetService("Selection")
local function review(source, emit)
    local block
    for n, raw in ipairs(source:split("\n")) do
        local line, i = "", 1
        while i <= #raw do
            if block then
                local _, last = raw:find(block, i, true)
                if not last then break end
                block, i = nil, last + 1
                line ..= " "
            else
                local c = raw:sub(i,i)
                local comment = raw:sub(i,i+1) == "--"
                local start = comment and i+2 or i
                local eq = raw:match("^%[(=*)%[", start)
                if eq then
                    block = "]"..eq.."]"
                    i = start + 2 + #eq
                elseif comment then break
                elseif c == '"' or c == "'" or c == "`" then
                    i += 1
                    while i <= #raw do
                        local token = raw:sub(i,i)
                        i += token == "\\" and 2 or 1
                        if token == c then break end
                    end
                    line ..= " "
                else
                    line ..= c
                    i += 1
                end
            end
        end
        if line:match("^%s*while%s+[%w_]+%s*=[^=]") or line:match("^%s*if%s+[%w_]+%s*=[^=]") or line:match("^%s*elseif%s+[%w_]+%s*=[^=]") then
            emit(n, 2, "R01", "Possível erro na condição", "Confira se a comparação deve usar ==.")
        end
        local padded = " "..line
        if padded:match("%f[%a_]not%s+[%a_][%w_%.]*%s*[=~]=") then
            emit(n, 2, "R02", "Ordem do not", "Use not (a == b) para negar a comparação.")
        end
        if line:match("^%s*while%s+true%s+do%s+end%s*;?%s*$") then
            emit(n, 2, "R03", "Loop vazio", "Remova o loop ou inclua uma saída.")
        end
        if padded:match("[^%w_%.:]spawn%s*%(") or padded:match("[^%w_%.:]delay%s*%(") then
            emit(n, 3, "P03", "Agendamento antigo", "Avalie task.spawn ou task.delay.")
        end
        if (" "..line):match("[^%w_%.:]wait%s*%(") then
            emit(n, 2, "P01", "Espera antiga", "Avalie task.wait() e confira o intervalo.")
        end
        if line:match(":GetDescendants%s*%(") then
            emit(n, 3, "P02", "Custo de percorrer a árvore", "Em loops, evite buscas repetidas.")
        end
    end
end

local function navigate(obj, line)
    if not editor:OpenScriptDocumentAsync(obj) then return false end
    local doc = editor:FindScriptDocument(obj)
    return doc and doc:RequestSetSelectionAsync(line,1)
end

local function mount(parent)
    local function color(hex) return Color3.fromHex(hex) end
    local bg, panel, ink, muted, mint, amber = color("101723"),color("202D40"),color("F2F6FC"),color("B3C3D7"),color("63E6C0"),color("FFBF75")
    local function box(p, kind, x,y,w,h,fill,str,size,fg)
        local e = Instance.new(kind)
        e.Position = UDim2.fromOffset(x,y)
        e.Size = UDim2.new(w<=0 and 1 or 0,w,0,h)
        e.BorderSizePixel = 0
        e.BackgroundTransparency = fill and 0 or 1
        if fill then e.BackgroundColor3 = fill end
        if str then
            e.Text, e.TextSize, e.TextColor3 = str,size,fg or ink
            e.Font = Enum.Font.GothamMedium
            e.TextTruncate = Enum.TextTruncate.AtEnd
            if kind == "TextLabel" then e.TextXAlignment = Enum.TextXAlignment.Left end
        end
        if fill and kind == "TextButton" then
            Instance.new("UICorner",e).CornerRadius = UDim.new(0,8)
        end
        e.Parent = p
        return e
    end
    local root = box(parent,"Frame",0,0,0,0,bg)
    root.Size = UDim2.fromScale(1,1)
    local function label(p,x,y,w,h,t,s,c) return box(p,"TextLabel",x,y,w,h,nil,t,s,c) end
    label(root,16,12,-32,30,"RoDevKit",23,mint)
    local subtitle = label(root,16,43,-32,20,"REVISÃO DE SCRIPTS    /    LOCAL",11,muted)
    local function row(y, names)
        local list = {}
        for i,name in ipairs(names) do
            local b = box(root,"TextButton",0,y,10,34,panel,name,12,ink)
            b.Position = UDim2.new((i-1)/#names,16-(i-1)*24/#names,0,y)
            b.Size = UDim2.new(1/#names,-24/#names-8,0,34)
            list[i] = b
        end
        return list
    end
    local actions = row(76,{"Projeto","Seleção","Demo"})
    local status = label(root,16,120,-32,24,"Escolha o que analisar.",13,muted)
    local filters = row(154,{"Todos","Avisos","Dicas"})
    local scroll = box(root,"ScrollingFrame",16,202,-32,0,nil)
    scroll.Size = UDim2.new(1,-32,1,-216)
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = mint
    local results, filter, scope, busy = {},1,0,false
    local function render()
        local narrow = root.AbsoluteSize.X < 280
        subtitle.Text = narrow and "REVISÃO LOCAL" or "REVISÃO DE SCRIPTS    /    LOCAL"
        status.TextWrapped = true
        status.TextSize = narrow and 11 or 13
        status.Position = UDim2.fromOffset(16,narrow and 160 or 114)
        status.Size = UDim2.new(1,-32,0,narrow and 48 or 38)
        for j,group in ipairs({actions,filters}) do
            local top = j==1 and 76 or (narrow and 212 or 154)
            for i,b in ipairs(group) do
                if narrow then
                    b.Position = UDim2.fromOffset(16,top+(i-1)*28)
                    b.Size = UDim2.new(1,-32,0,25)
                else
                    b.Position = UDim2.new((i-1)/3,16-(i-1)*8,0,top)
                    b.Size = UDim2.new(1/3,-16,0,34)
                end
            end
        end
        local offset = narrow and 302 or 202
        scroll.Position = UDim2.fromOffset(16,offset)
        scroll.Size = UDim2.new(1,-32,1,-offset-12)
        scroll:ClearAllChildren()
        scroll.CanvasPosition = Vector2.zero
        local counts = {#results,0,0}
        local y = 0
        for _,r in ipairs(results) do
            counts[r.level] += 1
            if filter ~= 1 and filter ~= r.level then continue end
            local card = box(scroll,"TextButton",0,y,-8,narrow and 186 or 106,panel,"",12)
            card.AutoButtonColor = r.obj ~= nil
            label(card,12,8,-24,18,r.id.."  ·  L"..r.n.."  "..r.path,11,r.level==2 and amber or mint)
            label(card,12,30,-24,narrow and 54 or 22,r.title,narrow and 13 or 15,ink).TextWrapped = true
            local tip = label(card,12,narrow and 86 or 54,-24,narrow and 94 or 42,r.tip,13,muted)
            tip.TextWrapped = true
            if r.obj then
                card.Activated:Connect(function()
                    local ok, moved = pcall(navigate,r.obj,r.n)
                    if not ok or not moved then status.Text = "Não foi possível ir à linha. Analise de novo." end
                end)
            end
            y += narrow and 196 or 116
        end
        if y == 0 then
            local msg = scope == 0 and "Escolha Projeto ou Seleção para revisar scripts.\nUse Demo para explorar os filtros." or "Nenhum resultado neste filtro."
            label(scroll,0,8,-8,narrow and 155 or 94,msg,narrow and 12 or 14,muted).TextWrapped = true
        end
        scroll.CanvasSize = UDim2.fromOffset(0,y)
        for i,b in ipairs(filters) do
            b.Text = ({"Todos","Avisos","Dicas"})[i].."  "..counts[i]
            b.TextColor3 = i==filter and mint or muted
            actions[i].BackgroundColor3 = i==scope and mint or panel
            actions[i].TextColor3 = i==scope and bg or ink
        end
    end
    local function scan(mode)
        if busy then return end
        busy = true
        results,scope,filter = {},mode,1
        status.Text = "Analisando…"
        local seen,total,skipped = {},0,0
        local function inspect(obj,source)
            total += 1
            review(source,function(n,level,id,title,tip)
                table.insert(results,{obj=obj,path=obj and obj:GetFullName() or "Exemplo",n=n,level=level,id=id,title=title,tip=tip})
            end)
        end
        local function visit(obj)
            if seen[obj] or not obj:IsA("LuaSourceContainer") then return end
            seen[obj] = true
            local ok,src = pcall(function() return editor:GetEditorSource(obj) end)
            if ok then inspect(obj,src) else skipped += 1 end
            if (total+skipped)%30 == 0 then task.wait() end
        end
        local ok,err = pcall(function()
            if mode == 3 then
                inspect(nil,"if ready = true then\n    wait(1)\n    print(root:GetDescendants())\nend")
            else
                local roots = mode==1 and {game} or selection:Get()
                for _,obj in ipairs(roots) do
                    visit(obj)
                    for _,child in ipairs(obj:GetDescendants()) do visit(child) end
                end
            end
        end)
        busy = false
        status.Text = mode==3 and "DEMO   /   Dados fictícios" or string.format("%d scripts   ·   %d resultados   ·   %d ignorados",total,#results,skipped)
        if mode==2 and #selection:Get()==0 then status.Text = "Selecione um script ou pasta no Explorer." end
        if not ok then status.Text = "Análise incompleta. Confira o Output." warn(err) end
        render()
    end
    local function choose(i) filter=i render() end
    for i,b in ipairs(actions) do
        b.Activated:Connect(function() scan(i) end)
        filters[i].Activated:Connect(function() choose(i) end)
    end
    render()
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
    return scan,choose,scroll,status
end

local toolbar = plugin:CreateToolbar("RoDevKit")
local button = toolbar:CreateButton("RoDevKitReview","Abrir revisão de scripts","","RoDevKit")
button.ClickableWhenViewportHidden = true
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,true,false,390,560,330,370)
local widget = plugin:CreateDockWidgetPluginGuiAsync("RoDevKit.Review",info)
widget.Title = "RoDevKit"
mount(widget)
button.Click:Connect(function() widget.Enabled = not widget.Enabled end)
local function sync() button:SetActive(widget.Enabled) end
widget:GetPropertyChangedSignal("Enabled"):Connect(sync)
sync()
