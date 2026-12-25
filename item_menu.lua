-- MENU VẬT PHẨM: balo, ba lô đeo, kho đồ, kính nhìn đêm, đèn pin (tách từ emote_animation_v34)
if getgenv().YDI_ItemLoaded and getgenv().YDI_ItemCleanup then pcall(getgenv().YDI_ItemCleanup) end
getgenv().YDI_ItemLoaded = true
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
getgenv().YDI_UPath = function(p)
    local uid = tostring(game:GetService("Players").LocalPlayer.UserId)
    local dir, name, ext = p:match("^(.-)([^/]*)(%.[^%.]*)$")
    if not name then return p .. "_" .. uid end
    local np = dir .. name .. "_" .. uid .. ext
    pcall(function()
        if isfile and readfile and writefile and isfile(p) and not isfile(np) then
            if isfolder and makefolder and not isfolder("7yd7") then makefolder("7yd7") end
            local mark = "7yd7/_mig_" .. (p:gsub("[^%w]", "_"))
            if not isfile(mark) then
                writefile(np, readfile(p))
                writefile(mark, "1")
            end
        end
    end)
    return np
end

local Config = { OuterBtns = true, CamBtnPos = {}, CamBtnScale = {} }
local State = { hudEditorActive = false }
local ConfigPath = getgenv().YDI_UPath("7yd7/ItemSettings.json")
local function SaveConfig()
    if not isfolder("7yd7") then makefolder("7yd7") end
    writefile(ConfigPath, HttpService:JSONEncode(Config))
end
local function LoadConfig()
    local path = ConfigPath
    -- lần đầu: lấy cài đặt vật phẩm cũ từ file của script emote
    if not isfile(path) then path = getgenv().YDI_UPath("7yd7/EmoteSettings.json") end
    if isfile(path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do Config[k] = v end
        end
    end
    pcall(SaveConfig)
end
pcall(LoadConfig)
task.spawn(function()
    local last
    while true do
        task.wait(2)
        local ok, enc = pcall(function() return HttpService:JSONEncode(Config) end)
        if ok then
            if last ~= nil and enc ~= last then pcall(SaveConfig) end
            last = enc
        end
    end
end)

getgenv().YDI_JumpStyle = function(b, o)
    o = o or {}
    local oldRing = b:FindFirstChild("YDI_JumpRing")
    if oldRing then oldRing:Destroy() end
    local oldStroke = b:FindFirstChildOfClass("UIStroke")
    if oldStroke then oldStroke:Destroy() end
    if not o.keepFill then
        b.BackgroundColor3 = Color3.fromRGB(28, 29, 33)
        b.BackgroundTransparency = o.fill or 0.4
    end
    local cr = b:FindFirstChildOfClass("UICorner")
    if not cr then cr = Instance.new("UICorner"); cr.Parent = b end
    cr.CornerRadius = UDim.new(1, 0)
    local ring = Instance.new("Frame")
    ring.Name = "YDI_JumpRing"
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.fromScale(0.5, 0.5)
    ring.Size = UDim2.fromScale(o.inset or 0.84, o.inset or 0.84)
    ring.ZIndex = b.ZIndex + 1
    ring.Active = false
    ring.Parent = b
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(1, 0)
    rc.Parent = ring
    local st = Instance.new("UIStroke")
    st.Name = "JumpRingStroke"
    st.Color = o.ringColor or Color3.fromRGB(205, 206, 210)
    st.Transparency = o.ringTrans or 0.3
    st.Thickness = o.thick or 2.5
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = ring
    return st
end

getgenv().YDI_MenuUserScale = getgenv().YDI_MenuUserScale or 1
getgenv().YDI_AttachGrip = function(panel)
    local UIS = game:GetService("UserInputService")
    local sc = panel:FindFirstChild("MenuScale")
    if not sc then return end
    sc.Scale = getgenv().YDI_MenuUserScale or 1

    local grip = Instance.new("TextButton")
    grip.Name = "ResizeGrip"
    grip.AnchorPoint = Vector2.new(1, 1)
    grip.Position = UDim2.new(1, -2, 1, -2)
    grip.Size = UDim2.fromOffset(40, 40)
    grip.BackgroundTransparency = 1
    grip.Text = ""
    grip.AutoButtonColor = false
    grip.ZIndex = 60
    grip.Parent = panel
    for k = 1, 3 do
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Position = UDim2.fromOffset(31 - 5 * (k - 1) - 6, 31 - 5 * (k - 1) - 6)
        line.Size = UDim2.fromOffset(6 + 5 * k, 2)
        line.Rotation = -45
        line.BackgroundColor3 = Color3.new(1, 1, 1)
        line.BackgroundTransparency = 0.25
        line.BorderSizePixel = 0
        line.Active = false
        line.ZIndex = 61
        line.Parent = grip
    end

    local conn
    grip.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local base = panel.AbsoluteSize / math.max(sc.Scale, 0.05)
        local startPos, startScale = input.Position, getgenv().YDI_MenuUserScale or 1
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local minS = 0.6
        local maxS = math.max(minS, math.min(vp.X * 0.98 / base.X, vp.Y * 0.98 / base.Y, 3))
        if conn then conn:Disconnect() end
        conn = UIS.InputChanged:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            local d = i.Position - startPos
            local ns = math.clamp(startScale + d.X / base.X + d.Y / base.Y, minS, maxS)
            getgenv().YDI_MenuUserScale = ns
            sc.Scale = ns
        end)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and conn then
                conn:Disconnect()
                conn = nil
            end
        end)
    end)
    panel.Destroying:Connect(function() if conn then conn:Disconnect() end end)
end

getgenv().YDI_FontRoots = getgenv().YDI_FontRoots or setmetatable({}, {__mode = "k"})
getgenv().YDI_OrigFont = getgenv().YDI_OrigFont or setmetatable({}, {__mode = "k"})
getgenv().YDI_FontList = (function()
    local names = {"SourceSansBold", "SourceSans", "Gotham", "GothamMedium", "GothamBold", "GothamBlack", "TitanOne", "FredokaOne",
        "LuckiestGuy", "Bangers", "Cartoon", "Arcade", "Fantasy", "SciFi", "Antique", "Highway", "Code", "Creepster",
        "PermanentMarker", "PatrickHand", "IndieFlower", "Kalam", "AmaticSC", "DenkOne", "Fondamento", "GrenzeGotisch",
        "JosefinSans", "Jura", "Michroma", "Montserrat", "Nunito", "Oswald", "Roboto", "RobotoCondensed", "RobotoMono",
        "Sarpanch", "SpecialElite", "TitilliumWeb", "Ubuntu", "Merriweather", "Bodoni", "Garamond", "Arial", "ArialBold"}
    local out = {}
    for _, n in ipairs(names) do
        local ok = pcall(function() return Enum.Font[n] end)
        if ok then out[#out + 1] = n end
    end
    return out
end)()
-- đặt phông cho 1 chữ (f = nil: trả về phông cũ). Chữ dùng phông biểu tượng / phông riêng của game thì giữ nguyên.
getgenv().YDI_SetFontOn = function(o, f)
    local OF = getgenv().YDI_OrigFont
    if f then
        if OF[o] == nil then
            local fam = ""
            pcall(function() fam = o.FontFace.Family end)
            if not string.find(fam, "rbxasset://fonts/families/", 1, true) then return end
            OF[o] = o.Font
        end
        if o.Font ~= f then o.Font = f end
    elseif OF[o] ~= nil then
        o.Font = OF[o]
    end
end
getgenv().YDI_ApplyFont = function(root)
    if not root then return end
    getgenv().YDI_FontRoots[root] = true
    local name = Config.UIFont
    local font
    if name then
        local ok, f = pcall(function() return Enum.Font[name] end)
        if ok then font = f end
    end
    for _, o in ipairs(root:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and not o:GetAttribute("KeepFont") then
            getgenv().YDI_SetFontOn(o, font)
        end
    end
end
-- ===== Màu menu: màu chữ + số, màu khung (áp cho Cài đặt, Hướng dẫn chức năng, bảng Ngôn ngữ) =====
-- Config.MenuTextColor / Config.MenuFrameColor = {r, g, b} (0-255); để trống = màu mặc định.
-- Mỗi đối tượng được gắn "vai trò" (chữ chính / chữ phụ / khung) ở lần đầu, nên đổi màu nhiều lần hay đặt lại đều đúng.
getgenv().YDI_MenuColor = function(key)
    local c = Config[key]
    if type(c) == "table" and tonumber(c[1]) and tonumber(c[2]) and tonumber(c[3]) then
        return Color3.fromRGB(math.clamp(c[1], 0, 255), math.clamp(c[2], 0, 255), math.clamp(c[3], 0, 255))
    end
    return nil
end
-- Độ trong suốt của menu: khung chính / bảng phủ lên trên / nút bấm. Màu nào chọn cũng được áp độ trong suốt này.
getgenv().YDI_MenuAlpha = { panel = 0.35, layer = 0.2, btn = 0.4 }
getgenv().YDI_ApplyMenuTheme = function(root)
    if not root then return end
    local ALPHA = getgenv().YDI_MenuAlpha
    local BTN_C = Color3.fromRGB(45, 46, 50)
    local MC = getgenv().YDI_MenuColor
    local tc, fc = MC("MenuTextColor"), MC("MenuFrameColor")
    local WHITE_C, PANEL_C = Color3.new(1, 1, 1), Color3.fromRGB(24, 25, 27)
    local function isGray(c)
        local r, g, b = math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
        return r == g and g == b and (r == 190 or r == 200 or r == 215)
    end
    local list = root:GetDescendants()
    table.insert(list, 1, root)
    for _, o in ipairs(list) do
        local isText = o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
        -- nút/ô nền xám đậm (X, Ngôn ngữ, ô nhập...) cũng trong suốt
        if isText and o.BackgroundColor3 == BTN_C and o.BackgroundTransparency < 0.3 and not o:GetAttribute("YDIBtnRole") then
            o:SetAttribute("YDIBtnRole", true)
        end
        if o:GetAttribute("YDIBtnRole") then o.BackgroundTransparency = ALPHA.btn end
        if isText then
            local role = o:GetAttribute("YDITxtRole")
            if role == nil then
                if o.TextColor3 == WHITE_C then
                    role = "main"
                elseif isGray(o.TextColor3) then
                    role = "dim"
                    o:SetAttribute("YDIDimOrig", o.TextColor3)
                end
                if role then o:SetAttribute("YDITxtRole", role) end
            end
            if role == "main" then
                o.TextColor3 = tc or WHITE_C
            elseif role == "dim" then
                o.TextColor3 = tc and tc:Lerp(fc or PANEL_C, 0.25) or (o:GetAttribute("YDIDimOrig") or o.TextColor3)
            end
            -- chữ có định dạng (RichText) dùng thẻ màu trắng riêng
            if o.RichText then
                local orig = o:GetAttribute("YDIRichOrig")
                if orig == nil and string.find(o.Text, 'rgb(255,255,255)', 1, true) then
                    orig = o.Text
                    o:SetAttribute("YDIRichOrig", orig)
                end
                if orig then
                    local rep = tc and string.format("rgb(%d,%d,%d)", math.floor(tc.R * 255 + 0.5), math.floor(tc.G * 255 + 0.5), math.floor(tc.B * 255 + 0.5)) or "rgb(255,255,255)"
                    o.Text = (string.gsub(orig, "rgb%(255,255,255%)", rep))
                end
            end
        elseif o:IsA("Frame") then
            local role = o:GetAttribute("YDIFrameRole")
            if role == nil and o.BackgroundColor3 == PANEL_C and o.BackgroundTransparency < 1 then
                role = true
                o:SetAttribute("YDIFrameRole", true)
            end
            if role then
                o.BackgroundColor3 = fc or PANEL_C
                -- khung chính trong suốt nhiều hơn; bảng phủ lên trên (ngôn ngữ, phông, màu...) đậm hơn một chút để dễ đọc
                o.BackgroundTransparency = (o.ZIndex >= 10 and not o:IsA("ScreenGui")) and ALPHA.layer or ALPHA.panel
            end
        end
    end
end


;(function()
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local CoreGui = game:GetService("CoreGui")
    local parent = (gethui and gethui()) or CoreGui
    local LANG_FILE = "7yd7/guide_lang.txt"
    local LANG_ORDER = {"vi", "en"}
    local LANGS = {
        vi = {short = "VI", name = "Tiếng Việt", pick = "Chọn ngôn ngữ"},
        en = {short = "EN", name = "English", pick = "Choose language"},
    }
    local currentLang = "vi"
    pcall(function()
        if isfile(LANG_FILE) then currentLang = readfile(LANG_FILE) == "vi" and "vi" or "en" end
    end)
    local function T() return LANGS[currentLang] end
    local SETTXT = { vi = {}, en = {} }
    SETTXT.vi["backpack"], SETTXT.en["backpack"] = "Balo - bật nút ngoài", "Backpack - show button"
    SETTXT.vi["bagcolor"], SETTXT.en["bagcolor"] = "Ba lô: màu từng phần", "Backpack colors"
    SETTXT.vi["bagcolor_d"], SETTXT.en["bagcolor_d"] = "Chọn phần rồi chọn màu.", "Pick a part, then a color."
    SETTXT.vi["bagon"], SETTXT.en["bagon"] = "Đeo ba lô", "Wear a backpack"
    SETTXT.vi["bagon_d"], SETTXT.en["bagon_d"] = "Ba lô hiện trên người (chỉ mình bạn thấy) và có nút mở xem đồ bên trong.", "Shows a backpack on you (only you see it) with a button to open it."
    SETTXT.vi["bagsize"], SETTXT.en["bagsize"] = "Ba lô: kích cỡ", "Backpack size"
    SETTXT.vi["bagstrap"], SETTXT.en["bagstrap"] = "Ba lô: cỡ dây đeo", "Backpack strap size"
    SETTXT.vi["bagstyle"], SETTXT.en["bagstyle"] = "Ba lô: kiểu", "Backpack style"
    SETTXT.vi["bagstyle_d"], SETTXT.en["bagstyle_d"] = "Chạm để đổi kiểu ba lô.", "Tap to change the backpack."
    SETTXT.vi["bagy"], SETTXT.en["bagy"] = "Ba lô: cao / thấp", "Backpack height"
    SETTXT.vi["bagz"], SETTXT.en["bagz"] = "Ba lô: ra sau / vào trong", "Backpack depth"
    SETTXT.vi["binoon"], SETTXT.en["binoon"] = "Ống nhòm (vật phẩm)", "Binoculars (item)"
    SETTXT.vi["binoon_d"], SETTXT.en["binoon_d"] = "Cầm lên rồi bấm NHÌN XA, dùng + và − để phóng to, thu nhỏ.", "Equip, tap to look, use + and - to zoom."
    SETTXT.vi["binostyle"], SETTXT.en["binostyle"] = "Ống nhòm: kiểu (1 cổ điển, 2 điện tử)", "Style (1 classic, 2 digital)"
    SETTXT.vi["binozoom"], SETTXT.en["binozoom"] = "Ống nhòm: độ phóng ban đầu", "Default zoom"
    SETTXT.vi["btnimg"], SETTXT.en["btnimg"] = "Đổi hình nút ngoài", "Outer button image"
    SETTXT.vi["btnimg_d"], SETTXT.en["btnimg_d"] = "Chọn nút, nhập ID ảnh hoặc link https PNG/JPG rồi gửi. Để trống rồi gửi = hình gốc.", "Pick a button, enter an image ID or https PNG/JPG link, send. Send empty to restore."
    SETTXT.vi["btnimgdim"], SETTXT.en["btnimgdim"] = "Độ mờ (làm tối) ảnh nút", "Button image dimming"
    SETTXT.vi["btnimgtrans"], SETTXT.en["btnimgtrans"] = "Độ trong suốt ảnh nút", "Button image transparency"
    SETTXT.vi["center"], SETTXT.en["center"] = "Về giữa", "Center"
    SETTXT.vi["centerall"], SETTXT.en["centerall"] = "Đưa tất cả nút về giữa màn hình", "Center all buttons"
    SETTXT.vi["centerall_d"], SETTXT.en["centerall_d"] = "Cứu nút bị mất: xếp các nút ở giữa màn hình.", "Line buttons up at screen center."
    SETTXT.vi["defshort"], SETTXT.en["defshort"] = "Mặc định", "Default"
    SETTXT.vi["flashbtn"], SETTXT.en["flashbtn"] = "Đèn pin (vật phẩm)", "Flashlight (item)"
    SETTXT.vi["flashbtn_d"], SETTXT.en["flashbtn_d"] = "Thêm đèn pin vào balo. Cầm lên sẽ hiện nút bật / tắt. Đèn chiếu trước mặt nhân vật, chỉ mình bạn thấy.", "Adds a flashlight to your backpack. Hold it to get an on/off button. It shines forward and only you see it."
    SETTXT.vi["flbright"], SETTXT.en["flbright"] = "Đèn pin: độ sáng", "Flashlight brightness"
    SETTXT.vi["flcolor"], SETTXT.en["flcolor"] = "Đèn pin: chọn màu", "Flashlight colors"
    SETTXT.vi["flcolor_d"], SETTXT.en["flcolor_d"] = "Chọn phần cần đổi rồi chạm ô màu hoặc nhập mã màu.", "Pick a part, then tap a color or type a hex code."
    SETTXT.vi["flr6fwd"], SETTXT.en["flr6fwd"] = "Đèn R6 ngước lên: ra trước", "R6 look-up: forward"
    SETTXT.vi["flr6fwd_d"], SETTXT.en["flr6fwd_d"] = "Số lớn: đèn nhô ra trước bàn tay nhiều hơn.", "Higher: the flashlight sticks out further."
    SETTXT.vi["flr6side"], SETTXT.en["flr6side"] = "Đèn R6 ngước lên: trái / phải", "R6 look-up: left / right"
    SETTXT.vi["flr6up"], SETTXT.en["flr6up"] = "Đèn R6 ngước lên: lên / xuống", "R6 look-up: up / down"
    SETTXT.vi["flr6yaw"], SETTXT.en["flr6yaw"] = "Đèn R6 ngước lên: xoay trái / phải", "R6 look-up: turn flashlight"
    SETTXT.vi["flr6yaw_d"], SETTXT.en["flr6yaw_d"] = "Số dương: đầu đèn xoay qua phải.", "Positive: the lamp head turns right."
    SETTXT.vi["flrange"], SETTXT.en["flrange"] = "Đèn pin: độ xa", "Flashlight distance"
    SETTXT.vi["flskin"], SETTXT.en["flskin"] = "Đèn pin: skin", "Flashlight skin"
    SETTXT.vi["flskin_d"], SETTXT.en["flskin_d"] = "Chạm vào đèn để xem thông số rồi bấm Sử dụng.", "Tap a flashlight to see its stats, then press Use."
    SETTXT.vi["flvol"], SETTXT.en["flvol"] = "Đèn pin: âm lượng bật / tắt (%)", "Flashlight click volume (%)"
    SETTXT.vi["flvol_d"], SETTXT.en["flvol_d"] = "100 = mặc định, 0 = tắt tiếng, tối đa 10000 (rất to, dễ rè).", "100 = default, 0 = mute, up to 10000 (very loud, may distort)."
    SETTXT.vi["flwaist"], SETTXT.en["flwaist"] = "Đèn pin: treo ngoài ba lô", "Flashlight on your backpack"
    SETTXT.vi["flwaist_d"], SETTXT.en["flwaist_d"] = "Đang đeo ba lô: đèn chưa dùng sẽ treo bên hông ba lô.", "While wearing a backpack, the stored flashlight hangs on its side."
    SETTXT.vi["flwidth"], SETTXT.en["flwidth"] = "Đèn pin: độ rộng", "Flashlight width"
    SETTXT.vi["flwsize"], SETTXT.en["flwsize"] = "Đèn treo: kích cỡ", "Hung flashlight size"
    SETTXT.vi["grp_bag"], SETTXT.en["grp_bag"] = "Ba lô đeo", "Worn backpack"
    SETTXT.vi["grp_bino"], SETTXT.en["grp_bino"] = "Ống nhòm", "Binoculars"
    SETTXT.vi["grp_btn"], SETTXT.en["grp_btn"] = "Di chuyển nút", "Buttons"
    SETTXT.vi["grp_flash"], SETTXT.en["grp_flash"] = "Đèn pin", "Flashlight"
    SETTXT.vi["grp_inv"], SETTXT.en["grp_inv"] = "Balo / Kho đồ", "Inventory"
    SETTXT.vi["grp_night"], SETTXT.en["grp_night"] = "Kính nhìn đêm", "Night vision"
    SETTXT.vi["grp_torch"], SETTXT.en["grp_torch"] = "Đuốc", "Torch"
    SETTXT.vi["grp_view"], SETTXT.en["grp_view"] = "Góc nhìn / FOV", "View / FOV"
    SETTXT.vi["fovon"], SETTXT.en["fovon"] = "Chỉnh FOV", "Custom FOV"
    SETTXT.vi["fovon_d"], SETTXT.en["fovon_d"] = "Áp dụng cho mọi góc nhìn. Tắt: trả về FOV của game.", "Applies to every view. Off: back to the game's FOV."
    SETTXT.vi["fovvalue"], SETTXT.en["fovvalue"] = "FOV (góc rộng)", "Field of view"
    SETTXT.vi["seebody"], SETTXT.en["seebody"] = "Thấy thân dưới", "See your body"
    SETTXT.vi["seebody_d"], SETTXT.en["seebody_d"] = "Góc nhìn thứ nhất: nhìn thấy tay, thân và chân của nhân vật.", "First person: see your arms, torso and legs."
    SETTXT.vi["hidelower"], SETTXT.en["hidelower"] = "Ẩn thân dưới ở góc nhìn thứ nhất", "Hide lower body in first person"
    SETTXT.vi["hidelower_d"], SETTXT.en["hidelower_d"] = "Dùng cùng Thấy thân dưới.", "Used with See your body."
    SETTXT.vi["header"], SETTXT.en["header"] = "Menu vật phẩm", "Item menu"
    SETTXT.vi["img_bad"], SETTXT.en["img_bad"] = "ID không hợp lệ (chỉ nhập số)", "Invalid ID (numbers only)"
    SETTXT.vi["img_cleared"], SETTXT.en["img_cleared"] = "OK - đã về hình mặc định", "OK - back to the default image"
    SETTXT.vi["img_fail"], SETTXT.en["img_fail"] = "Không tải được ảnh từ ID này", "Could not load an image from this ID"
    SETTXT.vi["img_ok"], SETTXT.en["img_ok"] = "OK - đã đổi hình tâm ngắm", "OK - crosshair image changed"
    SETTXT.vi["invcustom"], SETTXT.en["invcustom"] = "Kho đồ riêng", "Custom inventory"
    SETTXT.vi["invcustom_d"], SETTXT.en["invcustom_d"] = "Thay balo mặc định bằng thanh ô đồ đẹp hơn. Món thừa mở bằng nút Balo bên ngoài.", "Replaces the default backpack. Open extra items with the outer backpack button."
    SETTXT.vi["invsize"], SETTXT.en["invsize"] = "Kích thước ô đồ", "Slot size"
    SETTXT.vi["invsize_d"], SETTXT.en["invsize_d"] = "Ô tự thu nhỏ nếu không đủ chỗ.", "Slots shrink if they do not fit."
    SETTXT.vi["invslots"], SETTXT.en["invslots"] = "Số ô đồ trên màn hình", "Slots on screen"
    SETTXT.vi["invslots_d"], SETTXT.en["invslots_d"] = "Ví dụ 4 thì hiện 4 món, muốn lấy thêm thì bấm nút Balo bên ngoài.", "E.g. 4 shows four items; tap the outer backpack button for more."
    SETTXT.vi["moveback"], SETTXT.en["moveback"] = "Quay về", "Back"
    SETTXT.vi["moveouter"], SETTXT.en["moveouter"] = "Di chuyển nút", "Move buttons"
    SETTXT.vi["nightbtn"], SETTXT.en["nightbtn"] = "Kính nhìn đêm (vật phẩm)", "Night vision goggles (item)"
    SETTXT.vi["nightbtn_d"], SETTXT.en["nightbtn_d"] = "Cầm kính sẽ tự đeo. Bấm vật phẩm lần nữa để tháo. Nút trăng khuyết bật / tắt.", "Equip to put them on. Tap the item again to take them off. The moon button toggles night vision."
    SETTXT.vi["nightmode"], SETTXT.en["nightmode"] = "Loại nhìn đêm", "Vision type"
    SETTXT.vi["nightmode_d"], SETTXT.en["nightmode_d"] = "Chọn 1 trong 3. Chỉ nhìn nhiệt độ thấy người xuyên tường.", "Pick one. Only thermal sees players through walls."
    SETTXT.vi["nv_green"], SETTXT.en["nv_green"] = "Xanh lá", "Green"
    SETTXT.vi["nv_thermal"], SETTXT.en["nv_thermal"] = "Nhiệt độ", "Thermal"
    SETTXT.vi["nv_white"], SETTXT.en["nv_white"] = "Trắng", "White"
    SETTXT.vi["nvbright"], SETTXT.en["nvbright"] = "Độ sáng nhìn đêm", "Night vision brightness"
    SETTXT.vi["nvgrain"], SETTXT.en["nvgrain"] = "Hiệu ứng hạt nhìn đêm", "Night vision grain"
    SETTXT.vi["nvhandx"], SETTXT.en["nvhandx"] = "Kính khi cầm: trái / phải", "Held goggles: left / right"
    SETTXT.vi["nvhandy"], SETTXT.en["nvhandy"] = "Kính khi cầm: lên / xuống", "Held goggles: up / down"
    SETTXT.vi["nvhandz"], SETTXT.en["nvhandz"] = "Kính khi cầm: ra trước / sau", "Held goggles: forward / back"
    SETTXT.vi["nvheadx"], SETTXT.en["nvheadx"] = "Kính trên đầu: trái / phải", "Goggles on head: left / right"
    SETTXT.vi["nvheady"], SETTXT.en["nvheady"] = "Kính trên đầu: lên / xuống", "Goggles on head: up / down"
    SETTXT.vi["nvheadz"], SETTXT.en["nvheadz"] = "Kính trên đầu: ra trước / sau", "Goggles on head: forward / back"
    SETTXT.vi["nvpower"], SETTXT.en["nvpower"] = "Độ nhìn đêm", "Night vision strength"
    SETTXT.vi["nvsize"], SETTXT.en["nvsize"] = "Kính nhìn đêm: cỡ kính", "Goggles size"
    SETTXT.vi["nvsize_d"], SETTXT.en["nvsize_d"] = "Kính tự vừa theo đầu. Kéo để chỉnh thêm.", "Fits your head automatically. Drag to fine-tune."
    SETTXT.vi["nvskin"], SETTXT.en["nvskin"] = "Kính nhìn đêm: skin", "Night vision goggles skin"
    SETTXT.vi["nvskin_d"], SETTXT.en["nvskin_d"] = "Chạm để đổi kiểu kính.", "Tap to change the goggles."
    SETTXT.vi["nvvol"], SETTXT.en["nvvol"] = "Kính nhìn đêm: âm lượng bật / tắt", "Goggles click volume"
    SETTXT.vi["nvwaist"], SETTXT.en["nvwaist"] = "Kính nhìn đêm: treo ngoài ba lô", "Goggles on your backpack"
    SETTXT.vi["nvwaist_d"], SETTXT.en["nvwaist_d"] = "Đang đeo ba lô: kính chưa dùng sẽ treo ngoài ba lô.", "While wearing a backpack, stored goggles hang on it."
    SETTXT.vi["nvwsize"], SETTXT.en["nvwsize"] = "Kính treo: kích cỡ", "Hung goggles size"
    SETTXT.vi["outer"], SETTXT.en["outer"] = "Bật nút ngoài", "Show on-screen buttons"
    SETTXT.vi["outer_d"], SETTXT.en["outer_d"] = "Tắt: ẩn tất cả nút ngoài (Shift Lock, Zoom, Free Cam).", "Off: hide all on-screen buttons (Shift Lock, Zoom, Free Cam)."
    SETTXT.vi["outerfill"], SETTXT.en["outerfill"] = "Độ mờ nền tròn đen", "Black circle opacity"
    SETTXT.vi["outerfill_d"], SETTXT.en["outerfill_d"] = "Phải: nền đen mờ hơn, nhìn xuyên qua. Trái: nền đen đặc hơn.", "Right: fainter black circle, see-through. Left: darker, more solid."
    SETTXT.vi["reset"], SETTXT.en["reset"] = "Đặt lại", "Reset"
    SETTXT.vi["resetlayout"], SETTXT.en["resetlayout"] = "Đặt lại bố cục nút", "Reset button layout"
    SETTXT.vi["resetlayout_d"], SETTXT.en["resetlayout_d"] = "Đưa mọi nút về vị trí và cỡ mặc định.", "Reset all buttons."
    SETTXT.vi["ringthick"], SETTXT.en["ringthick"] = "Độ dày viền trong suốt", "Translucent border thickness"
    SETTXT.vi["ringthick_d"], SETTXT.en["ringthick_d"] = "Phải: viền trong suốt quanh nút dày hơn. Trái: mỏng hơn.", "Right: thicker translucent border around buttons. Left: thinner."
    SETTXT.vi["ringtrans"], SETTXT.en["ringtrans"] = "Độ trong suốt của viền", "Border transparency"
    SETTXT.vi["ringtrans_d"], SETTXT.en["ringtrans_d"] = "Phải: viền trong suốt, nhìn xuyên qua. Trái: viền trắng đặc.", "Right: see-through border. Left: solid white border."
    SETTXT.vi["send"], SETTXT.en["send"] = "Gửi", "Send"
    SETTXT.vi["torchbright"], SETTXT.en["torchbright"] = "Đuốc: độ sáng", "Torch brightness"
    SETTXT.vi["torchon"], SETTXT.en["torchon"] = "Đuốc (vật phẩm)", "Torch (item)"
    SETTXT.vi["torchon_d"], SETTXT.en["torchon_d"] = "Cầm đuốc lên rồi bấm nút CHÂM LỬA.", "Equip, then tap the light button."
    SETTXT.vi["torchrange"], SETTXT.en["torchrange"] = "Đuốc: độ xa ánh sáng", "Torch light range"
    SETTXT.vi["waist_bag"], SETTXT.en["waist_bag"] = "Trên ba lô", "On bag"
    SETTXT.vi["waist_off"], SETTXT.en["waist_off"] = "Tắt", "Off"
    SETTXT.vi["chuteon"], SETTXT.en["chuteon"] = "Dù nhảy (vật phẩm)", "Parachute (item)"
    SETTXT.vi["chutefall"], SETTXT.en["chutefall"] = "Dù: tốc độ rơi", "Fall speed"
    SETTXT.vi["chutedive"], SETTXT.en["chutedive"] = "Dù: tốc độ lao nhanh", "Dive speed"
    SETTXT.vi["chutesize"], SETTXT.en["chutesize"] = "Dù: kích thước", "Canopy size"
    SETTXT.vi["chutelines"], SETTXT.en["chutelines"] = "Dù: số dây", "Number of lines"
    SETTXT.vi["chutelinelen"], SETTXT.en["chutelinelen"] = "Dù: chiều dài dây", "Line length"
    SETTXT.vi["chutelineth"], SETTXT.en["chutelineth"] = "Dù: độ dày dây", "Line thickness"
    SETTXT.vi["chutegores"], SETTXT.en["chutegores"] = "Dù: số múi", "Canopy panels"
    SETTXT.vi["chutecolor"], SETTXT.en["chutecolor"] = "Dù: màu (7 = cầu vồng)", "Color (7 = rainbow)"
    SETTXT.vi["chutetilt"], SETTXT.en["chutetilt"] = "Dù: nghiêng theo hướng bay", "Bank angle"
    SETTXT.vi["chutelean"], SETTXT.en["chutelean"] = "Dù: nghiêng trái / phải cố định", "Fixed lean"
    SETTXT.vi["chutesway"], SETTXT.en["chutesway"] = "Dù: độ lắc lư", "Sway"
    SETTXT.vi["chuteglide"], SETTXT.en["chuteglide"] = "Dù: tốc độ lượn", "Glide speed"
    SETTXT.vi["chuteopentime"], SETTXT.en["chuteopentime"] = "Dù: thời gian bung", "Opening time"
    SETTXT.vi["chuteauto"], SETTXT.en["chuteauto"] = "Dù: tự bung khi rơi", "Auto open"
    SETTXT.vi["chuteautoh"], SETTXT.en["chuteautoh"] = "Dù: độ cao tự bung", "Auto open height"
    SETTXT.vi["chutewind"], SETTXT.en["chutewind"] = "Gió: sức gió", "Wind strength"
    SETTXT.vi["chutewinddir"], SETTXT.en["chutewinddir"] = "Gió: hướng (0 = Bắc)", "Wind direction"
    SETTXT.vi["chutegust"], SETTXT.en["chutegust"] = "Gió: giật từng cơn", "Gusts"
    SETTXT.vi["chutestreak"], SETTXT.en["chutestreak"] = "Gió: hiện vệt gió", "Wind streaks"
    SETTXT.vi["torchcolor"], SETTXT.en["torchcolor"] = "Đuốc: màu lửa (7 = cầu vồng)", "Flame color"
    SETTXT.vi["torchflame"], SETTXT.en["torchflame"] = "Đuốc: cỡ ngọn lửa", "Flame size"
    SETTXT.vi["torchflicker"], SETTXT.en["torchflicker"] = "Đuốc: độ chập chờn", "Flicker"
    SETTXT.vi["torchsmoke"], SETTXT.en["torchsmoke"] = "Đuốc: khói", "Smoke"
    SETTXT.vi["torchspark"], SETTXT.en["torchspark"] = "Đuốc: tàn lửa", "Sparks"
    SETTXT.vi["torchsparkamt"], SETTXT.en["torchsparkamt"] = "Đuốc: lượng tàn lửa", "Spark amount"
    SETTXT.vi["torchshadow"], SETTXT.en["torchshadow"] = "Đuốc: đổ bóng", "Shadows"
    SETTXT.vi["torchauto"], SETTXT.en["torchauto"] = "Đuốc: cầm lên tự cháy", "Auto light"
    SETTXT.vi["torchwater"], SETTXT.en["torchwater"] = "Đuốc: xuống nước thì tắt", "Water puts it out"
    SETTXT.vi["torchfuel"], SETTXT.en["torchfuel"] = "Đuốc: phút cháy (0 = mãi)", "Burn minutes"
    SETTXT.vi["torchthrow"], SETTXT.en["torchthrow"] = "Đuốc: lực ném", "Throw power"
    SETTXT.vi["torchmax"], SETTXT.en["torchmax"] = "Đuốc: số đuốc đặt tối đa", "Max placed"
    SETTXT.vi["torchclear"], SETTXT.en["torchclear"] = "Thu hết đuốc đã đặt", "Remove placed torches"
    SETTXT.vi["clearbtn"], SETTXT.en["clearbtn"] = "Xóa", "Clear"
    SETTXT.vi["binoclear"], SETTXT.en["binoclear"] = "Xóa hết điểm đánh dấu", "Clear markers"
    SETTXT.vi["grp_chute"], SETTXT.en["grp_chute"] = "Dù nhảy", "Parachute"
    SETTXT.vi["binomax"], SETTXT.en["binomax"] = "Ống nhòm: phóng tối đa", "Max zoom"
    SETTXT.vi["binoreticle"], SETTXT.en["binoreticle"] = "Tâm ngắm (1 gốc, 2 vạch đo, 3 chấm, 4 khung)", "Reticle"
    SETTXT.vi["binofilter"], SETTXT.en["binofilter"] = "Lọc kính (1-5)", "Lens filter"
    SETTXT.vi["binobright"], SETTXT.en["binobright"] = "Ống nhòm: độ sáng", "Brightness"
    SETTXT.vi["binoinfo"], SETTXT.en["binoinfo"] = "Hiện cự ly, hướng, độ cao", "Show range and compass"
    SETTXT.vi["binoshake"], SETTXT.en["binoshake"] = "Ống nhòm: độ rung tay", "Hand shake"
    SETTXT.vi["binostable"], SETTXT.en["binostable"] = "Ống nhòm: chống rung", "Stabilizer"
    SETTXT.vi["binomarks"], SETTXT.en["binomarks"] = "Số điểm đánh dấu tối đa", "Max markers"
    local function stx(k)
        local t = SETTXT[currentLang]
        return (t and t[k]) or SETTXT.en[k] or k
    end
    getgenv().YDI_Stx = stx

    do
        local o = parent:FindFirstChild("7yd7item_Settings")
        if o then o:Destroy() end
    end
    local setGui = Instance.new("ScreenGui")
    setGui.Name = "7yd7item_Settings"
    do
        local o = parent:FindFirstChild("7yd7item_Settings")
        if o then o:Destroy() end
    end
    setGui.ResetOnSpawn = false
    setGui.IgnoreGuiInset = true
    setGui.DisplayOrder = 10003
    setGui.Enabled = false
    setGui.Parent = parent
    getgenv().YDI_SettingsGui = setGui
    if getgenv().YDI_Sfx then pcall(getgenv().YDI_Sfx.hook, setGui) end

    local setBtn, setPanel
    local setConns = {}
    local function clearSetConns()
        for _, c in ipairs(setConns) do pcall(function() c:Disconnect() end) end
        setConns = {}
    end
    local setToken, setClosing = 0, false
    local function closeSettings(instant)
        if not setGui.Enabled then return end
        if setClosing and instant ~= true then return end
        clearSetConns()
        if getgenv().YDI_FlPop then getgenv().YDI_FlPop:Destroy() getgenv().YDI_FlPop = nil end
        setToken = setToken + 1
        local my = setToken
        local sc = setPanel and setPanel:FindFirstChild("MenuScale")
        if instant == true or Config.MenuAnim == false or not sc then
            setClosing = false
            setGui.Enabled = false
            return
        end
        setClosing = true
        local tw = game:GetService("TweenService"):Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.05})
        tw.Completed:Connect(function()
            if my == setToken then setGui.Enabled = false; setClosing = false end
        end)
        tw:Play()
    end

    local function resetLayout(centerTools)
        pcall(function()
            local ct = getgenv().YDI_CamTools
            if ct then if centerTools then ct.center() else ct.reset() end end
        end)
        task.defer(function() pcall(getgenv().YDI_RebuildSettings) end)
    end
    local SETTINGS = {
        { type = "header", tx = "grp_night" },
        { type = "toggle", key = "NightBtn",      tx = "nightbtn",   default = false },
        { type = "nightpick", tx = "nightmode" },
        { type = "nvskin", tx = "nvskin" },
        { type = "waistpick", key = "NVWaist", tx = "nvwaist", default = "off" },
        { type = "slider", key = "NVWaistSize", tx = "nvwsize", min = 50, max = 150, step = 5, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "NVVol",         tx = "nvvol", min = 0, max = 500, step = 10, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "NVSize",        tx = "nvsize", min = 50, max = 150, step = 5, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "NVHeadY", tx = "nvheady", min = -1, max = 1, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NVHeadZ", tx = "nvheadz", min = -1, max = 1, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NVHeadX", tx = "nvheadx", min = -1, max = 1, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NVHandY", tx = "nvhandy", min = -2, max = 2, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NVHandZ", tx = "nvhandz", min = -2, max = 2, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NVHandX", tx = "nvhandx", min = -2, max = 2, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "NightPower",    tx = "nvpower",    min = 0, max = 100, step = 5, default = 60, fmt = "%.0f%%" },
        { type = "slider", key = "NightBright",   tx = "nvbright",   min = 0, max = 100, step = 5, default = 50, fmt = "%.0f%%" },
        { type = "slider", key = "NightGrain",    tx = "nvgrain",    min = 0, max = 100, step = 5, default = 50, fmt = "%.0f%%" },
        { type = "header", tx = "grp_flash" },
        { type = "toggle", key = "FlashBtn",      tx = "flashbtn",   default = false },
        { type = "waistpick", key = "FlashWaist", tx = "flwaist", default = "off" },
        { type = "slider", key = "FlashWaistSize", tx = "flwsize", min = 50, max = 150, step = 5, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "FlashVol",      tx = "flvol",      min = 0, max = 10000, step = 50, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "FlashR6Z",      tx = "flr6fwd",    min = -2, max = 2, step = 0.1, default = 0, fmt = "%.1f" },
        { type = "slider", key = "FlashR6Y",      tx = "flr6up",     min = -2, max = 2, step = 0.1, default = 0, fmt = "%.1f" },
        { type = "slider", key = "FlashR6X",      tx = "flr6side",   min = -2, max = 2, step = 0.1, default = 0, fmt = "%.1f" },
        { type = "slider", key = "FlashR6Turn",   tx = "flr6yaw",    min = -45, max = 45, step = 1, default = 0, fmt = "%.0f°" },
        { type = "flskin", tx = "flskin" },
        { type = "flcolor", tx = "flcolor" },
        { type = "header", tx = "grp_torch" },
        { type = "toggle", key = "TorchOn", tx = "torchon", default = true },
        { type = "slider", key = "TorchRange", tx = "torchrange", min = 10, max = 60, step = 2, default = 36, fmt = "%.0f" },
        { type = "slider", key = "TorchBright", tx = "torchbright", min = 20, max = 300, step = 10, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "TorchColor", tx = "torchcolor", min = 1, max = 7, step = 1, default = 1, fmt = "%.0f" },
        { type = "slider", key = "TorchFlame", tx = "torchflame", min = 30, max = 400, step = 10, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "TorchFlicker", tx = "torchflicker", min = 0, max = 100, step = 5, default = 30, fmt = "%.0f%%" },
        { type = "toggle", key = "TorchSmoke", tx = "torchsmoke", default = true },
        { type = "toggle", key = "TorchSpark", tx = "torchspark", default = true },
        { type = "slider", key = "TorchSparkAmt", tx = "torchsparkamt", min = 0, max = 500, step = 25, default = 100, fmt = "%.0f%%" },
        { type = "toggle", key = "TorchShadow", tx = "torchshadow", default = true },
        { type = "toggle", key = "TorchAuto", tx = "torchauto", default = false },
        { type = "toggle", key = "TorchWater", tx = "torchwater", default = true },
        { type = "slider", key = "TorchFuel", tx = "torchfuel", min = 0, max = 30, step = 1, default = 0, fmt = "%.0f" },
        { type = "slider", key = "TorchThrow", tx = "torchthrow", min = 20, max = 150, step = 5, default = 60, fmt = "%.0f" },
        { type = "slider", key = "TorchMax", tx = "torchmax", min = 1, max = 30, step = 1, default = 10, fmt = "%.0f" },
        { type = "button", tx = "torchclear", btn = "clearbtn", action = function() if getgenv().YDI_TorchClear then getgenv().YDI_TorchClear() end end },
        { type = "header", tx = "grp_bino" },
        { type = "toggle", key = "BinoOn", tx = "binoon", default = true },
        { type = "slider", key = "BinoStyle", tx = "binostyle", min = 1, max = 2, step = 1, default = 1, fmt = "%.0f" },
        { type = "slider", key = "BinoZoom", tx = "binozoom", min = 2, max = 12, step = 0.5, default = 4, fmt = "x%.1f" },
        { type = "slider", key = "BinoMax", tx = "binomax", min = 12, max = 60, step = 2, default = 30, fmt = "x%.0f" },
        { type = "slider", key = "BinoReticle", tx = "binoreticle", min = 1, max = 4, step = 1, default = 2, fmt = "%.0f" },
        { type = "slider", key = "BinoFilter", tx = "binofilter", min = 1, max = 5, step = 1, default = 1, fmt = "%.0f" },
        { type = "slider", key = "BinoBright", tx = "binobright", min = -30, max = 50, step = 5, default = 0, fmt = "%.0f" },
        { type = "toggle", key = "BinoInfo", tx = "binoinfo", default = true },
        { type = "slider", key = "BinoShake", tx = "binoshake", min = 0, max = 200, step = 10, default = 30, fmt = "%.0f%%" },
        { type = "toggle", key = "BinoStable", tx = "binostable", default = false },
        { type = "slider", key = "BinoMarks", tx = "binomarks", min = 1, max = 20, step = 1, default = 5, fmt = "%.0f" },
        { type = "button", tx = "binoclear", btn = "clearbtn", action = function() if getgenv().YDI_BinoClear then getgenv().YDI_BinoClear() end end },
        { type = "header", tx = "grp_chute" },
        { type = "toggle", key = "ChuteOn", tx = "chuteon", default = true },
        { type = "slider", key = "ChuteFall", tx = "chutefall", min = 4, max = 80, step = 1, default = 14, fmt = "%.0f" },
        { type = "slider", key = "ChuteDive", tx = "chutedive", min = 40, max = 300, step = 5, default = 120, fmt = "%.0f" },
        { type = "slider", key = "ChuteSize", tx = "chutesize", min = 8, max = 60, step = 1, default = 16, fmt = "%.0f" },
        { type = "slider", key = "ChuteLines", tx = "chutelines", min = 8, max = 120, step = 4, default = 32, fmt = "%.0f" },
        { type = "slider", key = "ChuteLineLen", tx = "chutelinelen", min = 6, max = 30, step = 1, default = 11, fmt = "%.0f" },
        { type = "slider", key = "ChuteLineTh", tx = "chutelineth", min = 2, max = 15, step = 1, default = 4, fmt = "%.0f" },
        { type = "slider", key = "ChuteGores", tx = "chutegores", min = 6, max = 24, step = 2, default = 12, fmt = "%.0f" },
        { type = "slider", key = "ChuteColor", tx = "chutecolor", min = 1, max = 7, step = 1, default = 1, fmt = "%.0f" },
        { type = "slider", key = "ChuteTilt", tx = "chutetilt", min = 0, max = 45, step = 1, default = 20, fmt = "%.0f°" },
        { type = "slider", key = "ChuteLean", tx = "chutelean", min = -35, max = 35, step = 1, default = 0, fmt = "%.0f°" },
        { type = "slider", key = "ChuteSway", tx = "chutesway", min = 0, max = 20, step = 1, default = 6, fmt = "%.0f°" },
        { type = "slider", key = "ChuteGlide", tx = "chuteglide", min = 0, max = 100, step = 2, default = 28, fmt = "%.0f" },
        { type = "slider", key = "ChuteOpenTime", tx = "chuteopentime", min = 0.2, max = 3, step = 0.1, default = 1, fmt = "%.1fs" },
        { type = "toggle", key = "ChuteAuto", tx = "chuteauto", default = false },
        { type = "slider", key = "ChuteAutoH", tx = "chuteautoh", min = 30, max = 500, step = 10, default = 150, fmt = "%.0f" },
        { type = "slider", key = "ChuteWind", tx = "chutewind", min = 0, max = 80, step = 1, default = 8, fmt = "%.0f" },
        { type = "slider", key = "ChuteWindDir", tx = "chutewinddir", min = 0, max = 360, step = 15, default = 90, fmt = "%.0f°" },
        { type = "slider", key = "ChuteGust", tx = "chutegust", min = 0, max = 100, step = 5, default = 40, fmt = "%.0f%%" },
        { type = "toggle", key = "ChuteStreak", tx = "chutestreak", default = true },
        { type = "header", tx = "grp_bag" },
        { type = "toggle", key = "BagOn",         tx = "bagon",      default = false },
        { type = "bagstyle", tx = "bagstyle" },
        { type = "bagcolor", tx = "bagcolor" },
        { type = "slider", key = "BagSize",       tx = "bagsize",    min = 60, max = 220, step = 5, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "BagStrap",      tx = "bagstrap",   min = 10, max = 200, step = 5, default = 100, fmt = "%.0f%%" },
        { type = "slider", key = "BagY",          tx = "bagy",       min = -1, max = 1, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "slider", key = "BagZ",          tx = "bagz",       min = -0.5, max = 1, step = 0.05, default = 0, fmt = "%.2f" },
        { type = "header", tx = "grp_inv" },
        { type = "toggle", key = "BackpackBtn",   tx = "backpack",   default = true },
        { type = "toggle", key = "InvCustom",     tx = "invcustom",  default = true },
        { type = "slider", key = "InvSlots",      tx = "invslots", min = 1, max = 10, step = 1, default = 4, fmt = "%.0f" },
        { type = "slider", key = "InvSize",       tx = "invsize",  min = 36, max = 96, step = 2, default = 56, fmt = "%.0f px" },
        { type = "header", tx = "grp_view" },
        { type = "toggle", key = "FovOn",     tx = "fovon",     default = false },
        { type = "slider", key = "FovValue",  tx = "fovvalue",  min = 30, max = 120, step = 1, default = 90, fmt = "%.0f" },
        { type = "toggle", key = "SeeBody",   tx = "seebody",   default = false },
        { type = "toggle", key = "HideLower", tx = "hidelower", default = false },
        { type = "header", tx = "grp_btn" },
        { type = "toggle", key = "MoveOuter", tx = "moveouter", default = false,
          onChange = function(v) if v and getgenv().YDI_EnterMove then getgenv().YDI_EnterMove() end end },
        { type = "button", tx = "resetlayout", btn = "reset", action = function() resetLayout(false) end },
        { type = "button", tx = "centerall", btn = "center", action = function() resetLayout(true) end },
        { type = "toggle", key = "OuterBtns",     tx = "outer",      default = true },
        { type = "btnimg", tx = "btnimg" },
        { type = "slider", key = "BtnImgTrans",   tx = "btnimgtrans", min = 0, max = 100, step = 5, default = 0, fmt = "%.0f%%" },
        { type = "slider", key = "BtnImgDim",     tx = "btnimgdim",   min = 0, max = 100, step = 5, default = 0, fmt = "%.0f%%" },
        { type = "slider", key = "OuterRingThick", tx = "ringthick", min = 0.5, max = 8, step = 0.5, default = 3, fmt = "%.1f px" },
        { type = "slider", key = "OuterRingTrans", tx = "ringtrans", min = 0, max = 100, step = 5, default = 60, fmt = "%.0f%%" },
        { type = "slider", key = "OuterFill",      tx = "outerfill", min = 0, max = 100, step = 5, default = 40, fmt = "%.0f%%" },
    }
    local function getSet(def)
        local v = Config[def.key]
        if v == nil then return def.default end
        return v
    end

    local function mkS(class, props, par)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = par
        return o
    end

    local buildSettingsPanel
    getgenv().YDI_RebuildSettings = function() if buildSettingsPanel then buildSettingsPanel() end end
    local function setLang(code)
        currentLang = code
        pcall(function()
            if not isfolder("7yd7") then makefolder("7yd7") end
            writefile(LANG_FILE, code)
        end)
        
        buildSettingsPanel()
    end

    buildSettingsPanel = function()
        clearSetConns()
        if setPanel then setPanel:Destroy() end
        local WHITE = Color3.new(1, 1, 1)
        local PANEL = Color3.fromRGB(24, 25, 27)
        local BTN = Color3.fromRGB(45, 46, 50)

        setPanel = mkS("Frame", {
            Name = "SettingsPanel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.62, 0.86), BackgroundColor3 = PANEL, BackgroundTransparency = 0.35,
            BorderSizePixel = 0, Active = true,
        }, setGui)
        mkS("UISizeConstraint", {MaxSize = Vector2.new(680, 560), MinSize = Vector2.new(300, 220)}, setPanel)
        mkS("UICorner", {CornerRadius = UDim.new(0, 18)}, setPanel)
        mkS("UIStroke", {Color = WHITE, Transparency = 0.6, Thickness = 1.5}, setPanel)
        mkS("UIScale", {Name = "MenuScale"}, setPanel)
        getgenv().YDI_AttachGrip(setPanel)

        mkS("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 8), Size = UDim2.new(1, -140, 0, 40),
            Font = Enum.Font.SourceSansBold, Text = stx("header"), TextColor3 = WHITE, TextSize = 26,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, setPanel)

        local closeB = mkS("TextButton", {
            Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true, Font = Enum.Font.SourceSansBold,
            Text = "X", TextColor3 = Color3.fromRGB(255, 50, 50), TextSize = 28, ZIndex = 5,
        }, setPanel)
        mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, closeB)
        closeB.Activated:Connect(closeSettings)

        -- nút ngôn ngữ (kế bên dấu X)
        local langB = mkS("TextButton", {
            Name = "Language", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -58, 0, 10), Size = UDim2.fromOffset(56, 38),
            BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true, Font = Enum.Font.SourceSansBold,
            Text = T().short, TextColor3 = WHITE, TextSize = 22, ZIndex = 5,
        }, setPanel)
        mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, langB)

        -- bảng chọn ngôn ngữ (phủ lên bảng cài đặt)
        local picker = mkS("Frame", {
            Name = "LanguagePicker", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PANEL, BackgroundTransparency = 0,
            BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 20,
        }, setPanel)
        mkS("UICorner", {CornerRadius = UDim.new(0, 18)}, picker)
        mkS("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 8), Size = UDim2.new(1, -80, 0, 40),
            Font = Enum.Font.SourceSansBold, Text = T().pick, TextColor3 = WHITE, TextSize = 26,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
        }, picker)
        local pclose = mkS("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = BTN, BackgroundTransparency = 0.1, Font = Enum.Font.SourceSansBold, Text = "X",
            TextColor3 = Color3.fromRGB(255, 50, 50), TextSize = 28, ZIndex = 22,
        }, picker)
        mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, pclose)
        pclose.Activated:Connect(function() picker.Visible = false end)
        mkS("Frame", {
            Position = UDim2.fromOffset(14, 54), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 21,
        }, picker)
        local pscroll = mkS("ScrollingFrame", {
            BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 62), Size = UDim2.new(1, -20, 1, -72),
            CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5,
            ScrollBarImageColor3 = Color3.fromRGB(180, 180, 180), ZIndex = 21,
        }, picker)
        mkS("UIGridLayout", {CellSize = UDim2.new(0.5, -6, 0, 46), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pscroll)
        mkS("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, pscroll)
        for idx, code in ipairs(LANG_ORDER) do
            local d = LANGS[code]
            local b = mkS("TextButton", {
                LayoutOrder = idx, BackgroundColor3 = (code == currentLang) and Color3.fromRGB(70, 72, 80) or Color3.new(0, 0, 0),
                BackgroundTransparency = (code == currentLang) and 0.1 or 0.55, BorderSizePixel = 0, AutoButtonColor = true,
                Font = Enum.Font.SourceSansBold, Text = d.name .. "  (" .. d.short .. ")", TextColor3 = WHITE, TextSize = 20,
                TextWrapped = true, ZIndex = 22,
            }, pscroll)
            mkS("UICorner", {CornerRadius = UDim.new(0, 12)}, b)
            if code == currentLang then
                mkS("UIStroke", {Color = WHITE, Transparency = 0.4, Thickness = 1.5}, b)
            end
            b.Activated:Connect(function() setLang(code) end)
        end
        langB.Activated:Connect(function() picker.Visible = not picker.Visible end)

        mkS("Frame", {
            Position = UDim2.fromOffset(14, 54), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.7, BorderSizePixel = 0,
        }, setPanel)
        local scroll = mkS("ScrollingFrame", {
            Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 112),
            Size = UDim2.new(1, -20, 1, -122), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 5, ScrollBarImageColor3 = Color3.fromRGB(180, 180, 180),
        }, setPanel)
        mkS("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}, scroll)
        mkS("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, scroll)

        -- def.tx = tên chức năng, def.tx .. "_d" = chữ giải thích nhỏ bên dưới
        local function newRow(h, order, def, reserve)
            local row = mkS("Frame", {
                Name = "Row" .. order, LayoutOrder = order, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55,
                BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, h),
            }, scroll)
            mkS("UICorner", {CornerRadius = UDim.new(0, 12)}, row)
            mkS("UIStroke", {Color = WHITE, Transparency = 0.88, Thickness = 1}, row)
            mkS("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -(reserve + 14), 0, 26),
                Font = Enum.Font.SourceSansBold, TextSize = 20, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = WHITE, Text = stx(def.tx),
            }, row)
            if SETTXT.en[def.tx .. "_d"] then
                local wide = (def.type == "slider")
                mkS("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 32),
                    Size = wide and UDim2.new(1, -28, 0, 40) or UDim2.new(1, -(reserve + 14), 0, 40),
                    Font = Enum.Font.SourceSans, TextSize = 15, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = Color3.fromRGB(190, 190, 190), Text = stx(def.tx .. "_d"),
                }, row)
            end
            return row
        end

        local function addToggle(def, order)
            local row = newRow(80, order, def, 88)
            local sw = mkS("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(66, 32),
                Font = Enum.Font.SourceSansBold, TextSize = 16, TextColor3 = WHITE, Text = "", AutoButtonColor = false,
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, sw)
            mkS("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, sw)
            local knob = mkS("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromOffset(24, 24), ZIndex = 3}, sw)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
            local function paint(on)
                sw.BackgroundColor3 = on and Color3.fromRGB(90, 200, 120) or Color3.fromRGB(100, 100, 110)
                sw.Text = on and "ON" or "OFF"
                sw.TextXAlignment = on and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
                knob.AnchorPoint = Vector2.new(on and 1 or 0, 0.5)
                knob.Position = on and UDim2.new(1, 5, 0.5, 0) or UDim2.new(0, -5, 0.5, 0) -- bù UIPadding 9px, cách mép 4px
            end
            paint(getSet(def) and true or false)
            sw:SetAttribute("YDISfx", true) -- có tiếng riêng (bật/tắt), không dùng tiếng nhấn chung
            sw.Activated:Connect(function()
                if getgenv().YDI_Sfx then pcall(getgenv().YDI_Sfx.play, "toggle") end
                local v = not getSet(def)
                Config[def.key] = v
                pcall(SaveConfig)
                paint(v)
                if def.onChange then pcall(def.onChange, v) end
            end)
        end

        local function addSlider(def, order)
            local row = newRow(112, order, def, 96)
            local valLbl = mkS("TextLabel", {
                BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), Size = UDim2.fromOffset(80, 26),
                Font = Enum.Font.SourceSansBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Right,
                TextColor3 = Color3.fromRGB(255, 130, 170), Text = "",
            }, row)
            local track = mkS("TextButton", {
                Name = "SliderTrack",
                BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(14, 78), Size = UDim2.new(1, -28, 0, 28),
            }, row)
            local bar = mkS("Frame", {
                BackgroundColor3 = Color3.fromRGB(95, 97, 108), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 6), Active = false,
            }, track)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
            local fill = mkS("Frame", {BackgroundColor3 = Color3.fromRGB(90, 200, 120), BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), Active = false}, bar)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
            local knob = mkS("Frame", {
                BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(24, 24), ZIndex = 3, Active = false,
            }, track)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

            local cur = getSet(def)
            track:SetAttribute("YDISfx", true) -- chỉ dùng tiếng kéo, không thêm tiếng nhấn
            local function setFrac(f)
                f = math.clamp(f, 0, 1)
                local v = def.min + f * (def.max - def.min)
                v = math.clamp(math.floor(v / def.step + 0.5) * def.step, def.min, def.max)
                local ff = (v - def.min) / (def.max - def.min)
                fill.Size = UDim2.new(ff, 0, 1, 0)
                knob.Position = UDim2.new(ff, 0, 0.5, 0)
                valLbl.Text = string.format(def.fmt or "%.2f", v)
                if v ~= cur and getgenv().YDI_Sfx then
                    -- tiếng kéo điều chỉnh mỗi khi giá trị nhích; cao độ đổi nhẹ theo vị trí kéo
                    pcall(getgenv().YDI_Sfx.play, "drag", 0.9 + ff * 0.25)
                end
                cur = v
                Config[def.key] = v
            end
            setFrac((cur - def.min) / (def.max - def.min))

            local dragging = false
            local function fromInput(input)
                local w = track.AbsoluteSize.X
                if w > 0 then setFrac((input.Position.X - track.AbsolutePosition.X) / w) end
            end
            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    scroll.ScrollingEnabled = false
                    fromInput(input)
                end
            end)
            setConns[#setConns + 1] = UIS.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    fromInput(input)
                end
            end)
            setConns[#setConns + 1] = UIS.InputEnded:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                    scroll.ScrollingEnabled = true
                    Config[def.key] = cur
                    pcall(SaveConfig) -- chỉ lưu file khi thả tay
                end
            end)
        end

        local function addButton(def, order)
            local row = newRow(80, order, def, 112)
            local b = mkS("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(92, 36),
                BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true, Font = Enum.Font.SourceSansBold,
                Text = stx(def.btn or "open"), TextColor3 = WHITE, TextSize = 20,
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
            b.Activated:Connect(function() pcall(def.action) end)
        end

        local function addInput(def, order)
            local row = newRow(80, order, def, 124)
            local box = mkS("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(104, 36),
                BackgroundColor3 = BTN, BackgroundTransparency = 0.1, Font = Enum.Font.SourceSansBold, TextSize = 20,
                TextColor3 = WHITE, PlaceholderText = def.ph or stx("defshort"), PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
                ClearTextOnFocus = false, Text = (Config[def.key] ~= nil) and tostring(Config[def.key]) or "",
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, box)
            box.FocusLost:Connect(function()
                local n = tonumber(box.Text)
                if n then
                    Config[def.key] = n
                else
                    Config[def.key] = nil
                    box.Text = ""
                end
                pcall(SaveConfig)
            end)
        end

        -- bảng chọn phông chữ (phủ lên bảng cài đặt, mỗi nút hiển thị bằng chính phông đó)
        local function addTextInput(def, order)
            local row = newRow(132, order, def, 14)
            local box = mkS("TextBox", {
                Position = UDim2.fromOffset(14, 78), Size = UDim2.new(1, -124, 0, 32),
                BackgroundColor3 = BTN, BackgroundTransparency = 0.1, Font = Enum.Font.SourceSans, TextSize = 17,
                TextColor3 = WHITE, PlaceholderText = def.ph or "", PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
                ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = (def.key == "ShiftLockImgText") and tostring(Config.ShiftLockImg or "") or ((type(Config[def.key]) == "string") and Config[def.key] or ""),
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, box)
            mkS("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, box)
            local ab = mkS("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 78), Size = UDim2.fromOffset(96, 32),
                BackgroundColor3 = Color3.fromRGB(90, 200, 120), BackgroundTransparency = 0.1, AutoButtonColor = true,
                Font = Enum.Font.SourceSansBold, Text = stx(def.btn or "apply"), TextColor3 = WHITE, TextSize = 18,
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, ab)
            local status = mkS("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 112), Size = UDim2.new(1, -28, 0, 18),
                Font = Enum.Font.SourceSans, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(190, 190, 190), Text = "",
            }, row)
            local function apply()
                if def.onApply then
                    status.TextColor3 = Color3.fromRGB(190, 190, 190)
                    status.Text = "..."
                    def.onApply(box.Text, function(ok, msg)
                        status.TextColor3 = ok and Color3.fromRGB(120, 220, 140) or Color3.fromRGB(255, 120, 120)
                        status.Text = stx(msg)
                    end)
                    return
                end
                local rui = getgenv().YDI_RUI
                if not rui then return end
                status.TextColor3 = Color3.fromRGB(190, 190, 190)
                status.Text = "..."
                rui.Apply(box.Text, function(ok, msg)
                    if ok then
                        status.TextColor3 = Color3.fromRGB(120, 220, 140)
                        status.Text = (msg == "cleared") and "OK - đã xóa ảnh" or "OK - đã áp dụng ảnh"
                    else
                        status.TextColor3 = Color3.fromRGB(255, 120, 120)
                        status.Text = tostring(msg)
                    end
                end)
            end
            ab.Activated:Connect(apply)
            box.FocusLost:Connect(function(enter) if enter then apply() end end)
        end

        local NEWROWS = {}
        function NEWROWS.bagstyle(def, order)
            local B = getgenv().YDI_Bag
            if not B then return end
            local row = newRow(218, order, def, 14)
            local strokes = {}
            local function paint()
                local cur = B.style()[1]
                for id, st in pairs(strokes) do
                    st.Color = id == cur and Color3.fromRGB(90, 220, 130) or WHITE
                    st.Transparency, st.Thickness = id == cur and 0 or 0.8, id == cur and 2.5 or 1
                end
            end
            for i, k in ipairs(B.STYLES) do
                local b = mkS("TextButton", {
                    Position = UDim2.new((i - 1) / 4, 6, 0, 58), Size = UDim2.new(1 / 4, -10, 0, 150),
                    BackgroundColor3 = Color3.fromRGB(70, 74, 86), BackgroundTransparency = 0.15, AutoButtonColor = true, Text = "",
                }, row)
                mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
                local view = mkS("ViewportFrame", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -28), Active = false,
                    Ambient = Color3.fromRGB(170, 170, 180), LightColor = WHITE, LightDirection = Vector3.new(-1, -1.5, -1),
                }, b)
                local model = Instance.new("Model")
                B.build(model, k, false)
                model.Parent = view
                local cam = Instance.new("Camera")
                cam.FieldOfView = 30
                local target = Vector3.new(0, 0, 0.9)
                cam.CFrame = CFrame.lookAt(target + Vector3.new(0.5, 0.3, 1).Unit * 5, target)
                cam.Parent, view.CurrentCamera = view, cam
                mkS("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.new(0, 2, 1, -26), Size = UDim2.new(1, -4, 0, 24),
                    Font = Enum.Font.SourceSansBold, Text = k[2], TextColor3 = WHITE, TextSize = 14, TextScaled = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, b)
                strokes[k[1]] = mkS("UIStroke", {Color = WHITE, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
                b.Activated:Connect(function()
                    Config.BagStyle, Config.BagColors = k[1], nil
                    pcall(SaveConfig)
                    paint()
                end)
            end
            paint()
        end

        function NEWROWS.bagcolor(def, order)
            local B = getgenv().YDI_Bag
            if not B then return end
            local row = newRow(224, order, def, 14)
            local cur, tabs, hexBox = "body", {}, nil
            local function refresh()
                for k, b in pairs(tabs) do b.BackgroundColor3 = k == cur and Color3.fromRGB(90, 200, 120) or BTN end
                hexBox.Text = B.colorOf(cur):ToHex():upper()
            end
            local function apply(hex)
                if not B.hex(hex) then refresh() return end
                if type(Config.BagColors) ~= "table" then Config.BagColors = {} end
                Config.BagColors[cur] = hex:gsub("#", "")
                pcall(SaveConfig)
                refresh()
            end
            local function button(text, pos, size)
                local b = mkS("TextButton", {
                    Position = pos, Size = size, BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true,
                    Font = Enum.Font.SourceSansBold, TextSize = 15, TextColor3 = WHITE, Text = text,
                }, row)
                mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
                return b
            end
            for i, e in ipairs(B.PARTS) do
                tabs[e[1]] = button(e[2], UDim2.new((i - 1) / 6, 8, 0, 58), UDim2.new(1/6, -10, 0, 32))
                tabs[e[1]].Activated:Connect(function() cur = e[1]; refresh() end)
            end
            local swatches = {"FFFFFF", "B9BEC6", "5A5C64", "16161A", "4A3026", "8A5A32", "A88B5F", "D4A548", "FFD83C",
                "FF8A1E", "E5342F", "FF6FA5", "8C5CFF", "2D5BFF", "00A0EB", "3CC8A0", "5ACD46", "4E5B31"}
            for i, hex in ipairs(swatches) do
                local b = button("", UDim2.new(((i - 1) % 9) / 9, 10, 0, 100 + ((i - 1) // 9) * 38), UDim2.new(1/9, -8, 0, 32))
                b.BackgroundColor3, b.BackgroundTransparency = B.hex(hex), 0
                mkS("UIStroke", {Color = WHITE, Transparency = 0.6, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
                b.Activated:Connect(function() apply(hex) end)
            end
            hexBox = mkS("TextBox", {
                Position = UDim2.fromOffset(10, 180), Size = UDim2.new(0.5, -14, 0, 32), BackgroundColor3 = BTN, BackgroundTransparency = 0.1,
                Font = Enum.Font.SourceSansBold, TextSize = 17, TextColor3 = WHITE, Text = "", ClearTextOnFocus = false,
                PlaceholderText = "Mã màu, vd FF8800",
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, hexBox)
            hexBox.FocusLost:Connect(function() apply(hexBox.Text) end)
            button("Màu gốc của kiểu", UDim2.new(0.5, 4, 0, 180), UDim2.new(0.5, -14, 0, 32)).Activated:Connect(function()
                Config.BagColors = nil
                pcall(SaveConfig)
                refresh()
            end)
            refresh()
        end

        function NEWROWS.waistpick(def, order)
            local row = newRow(124, order, def, 0)
            local holder = mkS("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 74), Size = UDim2.new(1, -28, 0, 40)}, row)
            local btns = {}
            local function paint()
                local cur = Config[def.key] == "bag" and "bag" or "off" -- cài đặt cũ (eo trái / phải) coi như tắt
                for k, b in pairs(btns) do
                    b.BackgroundColor3 = (k == cur) and Color3.fromRGB(90, 200, 120) or BTN
                end
            end
            for i, k in ipairs({"bag", "off"}) do
                local b = mkS("TextButton", {
                    Position = UDim2.new((i - 1) / 2, 3, 0, 0), Size = UDim2.new(1 / 2, -6, 1, 0),
                    BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true,
                    Font = Enum.Font.SourceSansBold, TextSize = 17, TextColor3 = WHITE, Text = stx("waist_" .. k),
                }, holder)
                mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
                btns[k] = b
                b.Activated:Connect(function()
                    Config[def.key] = k
                    pcall(SaveConfig)
                    paint()
                end)
            end
            paint()
        end

        function NEWROWS.nightpick(def, order)
            local row = newRow(124, order, def, 0)
            local holder = mkS("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 74), Size = UDim2.new(1, -28, 0, 40)}, row)
            local btns = {}
            local function paint()
                local cur = Config.NightMode or "green"
                for k, b in pairs(btns) do
                    b.BackgroundColor3 = (k == cur) and Color3.fromRGB(90, 200, 120) or BTN
                end
            end
            for i, k in ipairs({"green", "white", "thermal"}) do
                local b = mkS("TextButton", {
                    Position = UDim2.new((i - 1) / 3, 3, 0, 0), Size = UDim2.new(1 / 3, -6, 1, 0),
                    BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true,
                    Font = Enum.Font.SourceSansBold, TextSize = 18, TextColor3 = WHITE, Text = stx("nv_" .. k),
                }, holder)
                mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
                btns[k] = b
                b.Activated:Connect(function()
                    Config.NightMode = k
                    pcall(SaveConfig)
                    paint()
                end)
            end
            paint()
        end

        -- đổi hình nút ngoài: chọn nút + dán link + gửi
        -- khung skin đèn pin: 5 ô mỗi hàng, ảnh xem trước là mô hình 3D thật
        local flColorRefresh
        function NEWROWS.flskin(def, order)
            local FL = getgenv().YDI_Flash
            if not FL then return end
            local lines = math.ceil(#FL.SKINS / 5)
            local row = newRow(66 + lines * 102, order, def, 14)
            local holder = mkS("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 0, lines * 102)}, row)
            mkS("UIGridLayout", {CellSize = UDim2.new(1/5, -5, 0, 96), CellPadding = UDim2.fromOffset(5, 6), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
            local cells = {}
            local paint

            -- {khóa, tên, đơn vị}
            local STATS = {{"bright", "☀️ Độ sáng", ""}, {"width", "↔️ Độ rộng", "°"}, {"range", "🎯 Độ xa", " stud"}, {"mins", "🔋 Thời lượng", " phút"}}
            local lo, hi, all = {}, {}, {}
            for _, k in ipairs(FL.SKINS) do
                all[k[1]] = FL.stats(k)
                for _, e in ipairs(STATS) do
                    local v = all[k[1]][e[1]]
                    lo[e[1]], hi[e[1]] = math.min(lo[e[1]] or v, v), math.max(hi[e[1]] or v, v)
                end
            end
            local function ratio(id, key) return (all[id][key] - lo[key]) / math.max(1, hi[key] - lo[key]) end
            -- số sao: điểm tổng 4 chỉ số, đèn yếu nhất 1 sao, mạnh nhất 5 sao
            local score, stars, worst, best = {}, {}, math.huge, -math.huge
            for id in pairs(all) do
                score[id] = ratio(id, "bright") * 0.3 + ratio(id, "width") * 0.2 + ratio(id, "range") * 0.3 + ratio(id, "mins") * 0.2
                worst, best = math.min(worst, score[id]), math.max(best, score[id])
            end
            for id, v in pairs(score) do stars[id] = 1 + math.floor((v - worst) / math.max(0.001, best - worst) * 4 + 0.5) end

            local function preview(parent, k, pos, size)
                local view = mkS("ViewportFrame", {
                    BackgroundTransparency = 1, Position = pos, Size = size, Active = false,
                    Ambient = Color3.fromRGB(170, 170, 180), LightColor = WHITE, LightDirection = Vector3.new(-1, -1.5, 1),
                }, parent)
                local model = Instance.new("Model")
                local m = FL.buildModel(model, k)
                m.lens.Transparency = 0
                model.Parent = view
                local cam = Instance.new("Camera")
                cam.FieldOfView = 30
                local target = Vector3.new(0, m.previewY, -0.14)
                cam.CFrame = CFrame.lookAt(target + Vector3.new(1, 0.45, -0.7).Unit * m.previewDist, target)
                cam.Parent, view.CurrentCamera = view, cam
                return view
            end

            -- menu nhỏ thông tin đèn, nằm ngoài cạnh bảng cài đặt
            if getgenv().YDI_FlPop then getgenv().YDI_FlPop:Destroy() end
            local screen = mkS("Frame", {Name = "FlashInfo", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50},
                getgenv().YDI_SettingsGui)
            getgenv().YDI_FlPop = screen
            local W, H = 230, 300
            local pop, popScale, anchor, openId
            local function close()
                if pop then pop:Destroy() end
                pop, anchor, openId = nil, nil, nil
            end
            local function placePop()
                local panelF = row:FindFirstAncestor("SettingsPanel")
                if not (pop and panelF) then return end
                local o, vs = screen.AbsolutePosition, screen.AbsoluteSize
                local k = math.min(1, (vs.Y - 12) / H)
                popScale.Scale = k
                local w, h = W * k, H * k
                local p, ps = panelF.AbsolutePosition - o, panelF.AbsoluteSize
                local c, cs = anchor.AbsolutePosition - o, anchor.AbsoluteSize
                local x
                if p.X + ps.X + 8 + w <= vs.X then x = p.X + ps.X + 8 -- bên phải bảng
                elseif p.X - 8 - w >= 0 then x = p.X - 8 - w -- bên trái bảng
                elseif c.X + cs.X + 6 + w <= vs.X then x = c.X + cs.X + 6 -- màn hình hẹp: cạnh ô vừa chọn
                else x = math.max(4, c.X - 6 - w) end
                pop.Position = UDim2.fromOffset(x, math.clamp(c.Y + cs.Y / 2 - h / 2, 6, math.max(6, vs.Y - h - 6)))
            end
            local function open(k, cell)
                close()
                openId, anchor = k[1], cell
                local st, id = all[k[1]], k[1]
                pop = mkS("Frame", {
                    Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.fromRGB(24, 25, 27), BackgroundTransparency = 0.05,
                    BorderSizePixel = 0, Active = true,
                }, screen)
                popScale = mkS("UIScale", {}, pop)
                mkS("UICorner", {CornerRadius = UDim.new(0, 14)}, pop)
                mkS("UIStroke", {Color = WHITE, Transparency = 0.5, Thickness = 1.5}, pop)
                local function text(str, y, h, size, color, x, w)
                    return mkS("TextLabel", {
                        BackgroundTransparency = 1, Position = UDim2.fromOffset(x or 10, y), Size = UDim2.fromOffset(w or (W - 20), h),
                        Font = Enum.Font.SourceSansBold, TextSize = size, TextColor3 = color or WHITE, Text = str,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }, pop)
                end
                text(k[2] .. (st.big and "  (cỡ to)" or "  (cỡ nhỏ)"), 6, 24, 18, nil, 10, W - 50)
                local x = mkS("TextButton", {
                    Position = UDim2.fromOffset(W - 34, 6), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = BTN,
                    Font = Enum.Font.SourceSansBold, Text = "X", TextSize = 20, TextColor3 = Color3.fromRGB(255, 70, 70),
                }, pop)
                mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, x)
                x.Activated:Connect(close)
                preview(pop, k, UDim2.fromOffset(10, 34), UDim2.fromOffset(W - 20, 72))
                text(string.rep("⭐", stars[id]) .. string.rep("☆", 5 - stars[id]), 108, 20, 17)
                local top, bottom
                for i, e in ipairs(STATS) do
                    local key, y = e[1], 132 + (i - 1) * 24
                    text(e[2], y, 18, 15)
                    text((key == "mins" and string.format("%d:%02d", math.floor(st[key]), math.floor(st[key] * 60 % 60 + 0.5) % 60) or st[key]) .. e[3], y, 18, 15, Color3.fromRGB(255, 210, 90), 140, 80)
                    local bar = mkS("Frame", {Position = UDim2.fromOffset(10, y + 18), Size = UDim2.fromOffset(W - 20, 3),
                        BackgroundColor3 = Color3.fromRGB(70, 72, 80), BorderSizePixel = 0}, pop)
                    mkS("Frame", {Size = UDim2.fromScale(0.08 + 0.92 * ratio(id, key), 1),
                        BackgroundColor3 = Color3.fromRGB(90, 220, 130), BorderSizePixel = 0}, bar)
                    if not top or ratio(id, key) > ratio(id, top[1]) then top = e end
                    if not bottom or ratio(id, key) < ratio(id, bottom[1]) then bottom = e end
                end
                text("Ưu: " .. top[2], 228, 16, 14, Color3.fromRGB(120, 230, 140))
                text("Nhược: " .. bottom[2], 244, 16, 14, Color3.fromRGB(255, 120, 120))
                local use = mkS("TextButton", {
                    Position = UDim2.fromOffset(10, H - 36), Size = UDim2.fromOffset(W - 20, 30), BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(90, 200, 120), Font = Enum.Font.SourceSansBold, TextSize = 18, TextColor3 = WHITE,
                    Text = FL.skinNow()[1] == id and "ĐANG DÙNG" or "SỬ DỤNG",
                }, pop)
                mkS("UICorner", {CornerRadius = UDim.new(0, 9)}, use)
                use.Activated:Connect(function()
                    if FL.skinNow()[1] ~= id then
                        FL.setSkin(id)
                        paint()
                        if flColorRefresh then flColorRefresh() end
                    end
                    close()
                end)
                pcall(getgenv().YDI_ApplyFont, pop)
                placePop()
            end
            function paint()
                local cur = FL.skinNow()[1]
                for id, c in pairs(cells) do
                    c.stroke.Color = id == cur and Color3.fromRGB(90, 220, 130) or WHITE
                    c.stroke.Transparency, c.stroke.Thickness = id == cur and 0 or 0.8, id == cur and 2.5 or 1
                end
            end
            for i, k in ipairs(FL.SKINS) do
                local b = mkS("TextButton", {
                    LayoutOrder = i, BackgroundColor3 = Color3.fromRGB(70, 74, 86), BackgroundTransparency = 0.15, AutoButtonColor = true, Text = "",
                }, holder)
                mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
                preview(b, k, UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -26))
                mkS("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 1), Size = UDim2.new(1, -4, 0, 14), ZIndex = 3,
                    Font = Enum.Font.SourceSansBold, Text = string.rep("⭐", stars[k[1]]), TextSize = 10, TextColor3 = WHITE,
                }, b)
                mkS("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.new(0, 2, 1, -24), Size = UDim2.new(1, -4, 0, 22),
                    Font = Enum.Font.SourceSansBold, Text = k[2], TextColor3 = WHITE, TextSize = 14, TextScaled = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, b)
                cells[k[1]] = {stroke = mkS("UIStroke", {Color = WHITE, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)}
                b.Activated:Connect(function()
                    if openId == k[1] then close() else open(k, b) end
                end)
            end
            paint()

            -- đóng khi đổi mục / cuộn khuất / đóng bảng; còn lại thì bám theo ô (khi kéo bảng)
            setConns[#setConns + 1] = game:GetService("RunService").RenderStepped:Connect(function()
                if not pop then return end
                local list = row.Parent
                local y = anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y / 2
                if not (getgenv().YDI_SettingsGui.Enabled and row.Visible and list and y >= list.AbsolutePosition.Y
                    and y <= list.AbsolutePosition.Y + list.AbsoluteSize.Y) then
                    close()
                else
                    placePop()
                end
            end)
        end

        -- khung skin kính nhìn đêm: 4 ô mỗi hàng, xem trước 3D
        function NEWROWS.nvskin(def, order)
            local G = getgenv().YDI_Goggles
            if not G then return end
            local lines = math.ceil(#G.SKINS / 3)
            local row = newRow(66 + lines * 132, order, def, 14)
            local holder = mkS("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 0, lines * 132)}, row)
            mkS("UIGridLayout", {CellSize = UDim2.new(1/3, -5, 0, 126), CellPadding = UDim2.fromOffset(5, 6), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
            local strokes = {}
            local function paint()
                local cur = G.skinNow()[1]
                for id, st in pairs(strokes) do
                    st.Color = id == cur and Color3.fromRGB(90, 220, 130) or WHITE
                    st.Transparency, st.Thickness = id == cur and 0 or 0.8, id == cur and 2.5 or 1
                end
            end
            for i, k in ipairs(G.SKINS) do
                local b = mkS("TextButton", {
                    LayoutOrder = i, BackgroundColor3 = Color3.fromRGB(70, 74, 86), BackgroundTransparency = 0.15, AutoButtonColor = true, Text = "",
                }, holder)
                mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
                local view = mkS("ViewportFrame", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -26), Active = false,
                    Ambient = Color3.fromRGB(170, 170, 180), LightColor = WHITE, LightDirection = Vector3.new(-1, -1.5, 1),
                }, b)
                local model = Instance.new("Model")
                G.build(model, k)
                model.Parent = view
                local cam = Instance.new("Camera")
                cam.FieldOfView = 30
                local target = Vector3.new(0, 0.2, -0.2)
                cam.CFrame = CFrame.lookAt(target + Vector3.new(0.7, 0.35, -1).Unit * 4.2, target)
                cam.Parent, view.CurrentCamera = view, cam
                mkS("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.new(0, 2, 1, -24), Size = UDim2.new(1, -4, 0, 22),
                    Font = Enum.Font.SourceSansBold, Text = k[2], TextColor3 = WHITE, TextSize = 14,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, b)
                strokes[k[1]] = mkS("UIStroke", {Color = WHITE, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
                b.Activated:Connect(function()
                    Config.NVSkin = k[1]
                    pcall(SaveConfig)
                    G.refresh()
                    paint()
                end)
            end
            paint()
        end

        local FL_PARTS = {{"body", "Thân"}, {"grip", "Tay cầm"}, {"ring", "Viền"}, {"head", "Đầu đèn"}, {"light", "Ánh sáng"}}
        local FL_SWATCH = {"FFFFFF", "B9BEC6", "5A5C64", "16161A", "8A5A32", "D4A548", "FFD83C", "FF8A1E", "E5342F",
            "FF6FA5", "FF2FB3", "8C5CFF", "2D5BFF", "00A0EB", "00E5FF", "3CC8A0", "5ACD46", "4E5B31"}
        function NEWROWS.flcolor(def, order)
            local FL = getgenv().YDI_Flash
            if not FL then return end
            local row = newRow(224, order, def, 14)
            local cur, tabs, hexBox = "body", {}, nil
            local function refresh()
                for k, b in pairs(tabs) do b.BackgroundColor3 = k == cur and Color3.fromRGB(90, 200, 120) or BTN end
                local c = FL.colorOf(cur)
                hexBox.Text = string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
            end
            local function apply(hex)
                if not FL.hexColor(hex) then refresh() return end
                if type(Config.FlashColors) ~= "table" then Config.FlashColors = {} end
                Config.FlashColors[cur] = hex:gsub("#", "")
                pcall(SaveConfig)
                FL.recolor()
                refresh()
            end
            local function button(text, pos, size, size2)
                local b = mkS("TextButton", {
                    Position = pos, Size = size, BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true,
                    Font = Enum.Font.SourceSansBold, TextSize = size2 or 16, TextColor3 = WHITE, Text = text,
                }, row)
                mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
                return b
            end
            for i, e in ipairs(FL_PARTS) do
                tabs[e[1]] = button(e[2], UDim2.new((i - 1) / 5, 8, 0, 58), UDim2.new(1/5, -10, 0, 32), 15)
                tabs[e[1]].Activated:Connect(function() cur = e[1]; refresh() end)
            end
            for i, hex in ipairs(FL_SWATCH) do
                local b = button("", UDim2.new(((i - 1) % 9) / 9, 10, 0, 100 + ((i - 1) // 9) * 38), UDim2.new(1/9, -8, 0, 32))
                b.BackgroundColor3, b.BackgroundTransparency = FL.hexColor(hex), 0
                mkS("UIStroke", {Color = WHITE, Transparency = 0.6, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
                b.Activated:Connect(function() apply(hex) end)
            end
            hexBox = mkS("TextBox", {
                Position = UDim2.fromOffset(10, 180), Size = UDim2.new(0.5, -14, 0, 32), BackgroundColor3 = BTN, BackgroundTransparency = 0.1,
                Font = Enum.Font.SourceSansBold, TextSize = 17, TextColor3 = WHITE, Text = "", ClearTextOnFocus = false,
                PlaceholderText = "Mã màu, vd FF8800",
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, hexBox)
            hexBox.FocusLost:Connect(function() apply(hexBox.Text) end)
            button("Màu gốc của skin", UDim2.new(0.5, 4, 0, 180), UDim2.new(0.5, -14, 0, 32)).Activated:Connect(function()
                Config.FlashColors = nil
                pcall(SaveConfig)
                FL.recolor()
                refresh()
            end)
            flColorRefresh = refresh
            refresh()
        end

        function NEWROWS.btnimg(def, order)
            local row = newRow(352, order, def, 14)
            local list = {
                {"ItemMenu", "Nút menu"}, {"NightVision", "Nhìn đêm"}, {"Flashlight", "Đèn pin"}, {"Backpack", "Balo"}, {"BagOpen", "Mở balo"}, {"Torch", "Đuốc"}, {"BinoView", "Nhìn xa"}, {"BinoIn", "Phóng +"}, {"BinoOut", "Thu −"},
            }
            local chosen, btns = "NightVision", {}
            local box
            local function pick(name)
                chosen = name
                for k, b in pairs(btns) do b.BackgroundColor3 = (k == name) and Color3.fromRGB(90, 200, 120) or BTN end
                if box then box.Text = type(Config.BtnImg) == "table" and Config.BtnImg[name] or "" end
            end
            for i, e in ipairs(list) do
                local b = mkS("TextButton", {
                    Position = UDim2.new(((i - 1) % 3) / 3, ((i - 1) % 3 == 0) and 14 or 6, 0, 74 + ((i - 1) // 3) * 34),
                    Size = UDim2.new(1 / 3, -12, 0, 30), BackgroundColor3 = BTN, BackgroundTransparency = 0.1,
                    AutoButtonColor = true, Font = Enum.Font.SourceSansBold, TextSize = 16, TextColor3 = WHITE, Text = e[2],
                }, row)
                mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
                btns[e[1]] = b
                b.Activated:Connect(function() pick(e[1]) end)
            end
            box = mkS("TextBox", {
                Position = UDim2.fromOffset(14, 216), Size = UDim2.new(1, -124, 0, 32), BackgroundColor3 = BTN,
                BackgroundTransparency = 0.1, Font = Enum.Font.SourceSans, TextSize = 17, TextColor3 = WHITE, Text = "",
                PlaceholderText = "ID hoặc https://...", PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
                ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, box)
            local send = mkS("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 216), Size = UDim2.fromOffset(96, 32),
                BackgroundColor3 = Color3.fromRGB(90, 200, 120), BackgroundTransparency = 0.1, AutoButtonColor = true,
                Font = Enum.Font.SourceSansBold, Text = stx("send"), TextColor3 = WHITE, TextSize = 18,
            }, row)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, send)
            local status = mkS("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 252), Size = UDim2.new(1, -28, 0, 18),
                Font = Enum.Font.SourceSans, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(190, 190, 190), Text = "",
            }, row)
            send.Activated:Connect(function()
                local api = getgenv().YDI_BtnImg
                if not api then status.Text = "Nút ngoài chưa sẵn sàng" return end
                status.TextColor3, status.Text = Color3.fromRGB(190, 190, 190), "..."
                api.set(chosen, box.Text, function(ok, msg)
                    status.TextColor3 = ok and Color3.fromRGB(120, 220, 140) or Color3.fromRGB(255, 120, 120)
                    status.Text = msg
                end)
            end)
            -- 4 nút dời ảnh + phóng to / thu nhỏ / đặt lại (áp cho nút đang chọn)
            local function control(txt, col, cols, y, dz, dx, dy, reset)
                local b = mkS("TextButton", {
                    Position = UDim2.new(col / cols, col == 0 and 14 or 5, 0, y), Size = UDim2.new(1 / cols, -12, 0, 32),
                    BackgroundColor3 = BTN, BackgroundTransparency = 0.1, AutoButtonColor = true,
                    Font = Enum.Font.SourceSansBold, TextSize = 19, TextColor3 = WHITE, Text = txt,
                }, row)
                mkS("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
                b.Activated:Connect(function()
                    local api = getgenv().YDI_BtnImg
                    local a = api and api.adjust(chosen, dz, dx, dy, reset)
                    if a then
                        status.TextColor3 = Color3.fromRGB(190, 190, 190)
                        status.Text = string.format("Zoom %d%%  |  ngang %d  |  dọc %d",
                            math.floor(a.z * 100 + 0.5), math.floor(a.x * 100 + 0.5), math.floor(a.y * 100 + 0.5))
                    else
                        status.TextColor3 = Color3.fromRGB(255, 120, 120)
                        status.Text = "Hãy gửi ảnh cho nút này trước"
                    end
                end)
            end
            control("◀", 0, 4, 276, 0, -0.05, 0)
            control("▶", 1, 4, 276, 0, 0.05, 0)
            control("▲", 2, 4, 276, 0, 0, -0.05)
            control("▼", 3, 4, 276, 0, 0, 0.05)
            control("Thu nhỏ −", 0, 3, 314, -0.1, 0, 0)
            control("Phóng to +", 1, 3, 314, 0.1, 0, 0)
            control("Đặt lại", 2, 3, 314, 0, 0, 0, true)
            pick(chosen)
        end

        local env0 = getgenv()
        local tabs, groupRows, curGroup = {}, {}, nil
        for i, def in ipairs(SETTINGS) do
            if def.type == "header" then
                curGroup = def.tx
                tabs[#tabs + 1] = curGroup
                groupRows[curGroup] = {}
            elseif def.type == "toggle" then addToggle(def, i)
            elseif def.type == "slider" then addSlider(def, i)
            elseif def.type == "input" then addInput(def, i)
            elseif def.type == "text" then addTextInput(def, i)
            elseif def.type == "nightpick" then NEWROWS.nightpick(def, i)
            elseif def.type == "waistpick" then NEWROWS.waistpick(def, i)
            elseif def.type == "bagstyle" then NEWROWS.bagstyle(def, i)
            elseif def.type == "bagcolor" then NEWROWS.bagcolor(def, i)
            elseif def.type == "btnimg" then NEWROWS.btnimg(def, i)
            elseif def.type == "flskin" then NEWROWS.flskin(def, i)
            elseif def.type == "nvskin" then NEWROWS.nvskin(def, i)
            elseif def.type == "flcolor" then NEWROWS.flcolor(def, i)
            elseif def.type == "button" then addButton(def, i) end
            if def.type ~= "header" and curGroup then
                local r = scroll:FindFirstChild("Row" .. i)
                if r then table.insert(groupRows[curGroup], r) end
            end
        end
        local tabBar = mkS("ScrollingFrame", {
            Name = "TabBar", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 62),
            Size = UDim2.new(1, -20, 0, 42), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X,
            ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0,
        }, setPanel)
        mkS("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center}, tabBar)
        local tabBtns = {}
        local showSubs = function() end
        local function showTab(g)
            env0.YDI_SetTab = g
            for name, rows in pairs(groupRows) do
                for _, r in ipairs(rows) do r.Visible = (name == g) end
            end
            showSubs(g)
            for name, b in pairs(tabBtns) do
                local on = (name == g)
                b.BackgroundColor3 = on and Color3.fromRGB(90, 200, 120) or BTN
                b.BackgroundTransparency = on and 0.05 or 0.3
            end
            scroll.CanvasPosition = Vector2.zero
        end
        for idx, g in ipairs(tabs) do
            local b = mkS("TextButton", {
                LayoutOrder = idx, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 36),
                BackgroundColor3 = BTN, BackgroundTransparency = 0.3, BorderSizePixel = 0, AutoButtonColor = true,
                Font = Enum.Font.SourceSansBold, TextSize = 19, TextColor3 = WHITE, Text = stx(g),
            }, tabBar)
            mkS("UICorner", {CornerRadius = UDim.new(1, 0)}, b)
            mkS("UIPadding", {PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)}, b)
            tabBtns[g] = b
            b.Activated:Connect(function() showTab(g) end)
        end
        -- nhảy tới một chức năng (dùng cho kết quả tìm kiếm ở Home): đổi tab, cuộn tới dòng và nháy viền xanh
        NEWROWS.jump = function(g, order)
            if env0.YDI_SetSub then env0.YDI_SetSub[g] = nil end -- hiện "Tất cả" để thấy đúng dòng cần tới
            showTab(g)
            task.spawn(function()
                task.wait(0.05)
                local r = scroll:FindFirstChild("Row" .. order)
                if not r then return end
                local ms = setPanel and setPanel:FindFirstChild("MenuScale")
                local k = (ms and ms.Scale > 0.01) and ms.Scale or 1
                scroll.CanvasPosition = Vector2.new(0, math.max(0, (r.AbsolutePosition.Y - scroll.AbsolutePosition.Y) / k + scroll.CanvasPosition.Y - 4))
                local st = r:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color = Color3.fromRGB(0, 160, 235); st.Transparency = 0.1; st.Thickness = 2.5
                    task.delay(1.6, function()
                        if st.Parent then st.Color = WHITE; st.Transparency = 0.88; st.Thickness = 1 end
                    end)
                end
            end)
        end
        local startTab = env0.YDI_SetTab
        if not (startTab and groupRows[startTab]) then startTab = tabs[1] end
        if startTab then showTab(startTab) end
        pcall(getgenv().YDI_ApplyMenuTheme, setPanel)
        getgenv().YDI_ApplyFont(setPanel)
    end
    local function openSettings()
        setToken = setToken + 1
        setClosing = false
        buildSettingsPanel()
        setGui.Enabled = true
        if getgenv().YDI_Sfx then pcall(getgenv().YDI_Sfx.play, "open") end
        local sc = setPanel and setPanel:FindFirstChild("MenuScale")
        if sc and Config.MenuAnim ~= false then
            sc.Scale = 0.05
            game:GetService("TweenService"):Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = getgenv().YDI_MenuUserScale or 1}):Play()
        end
    end

    -- chế độ "Di chuyển nút": bật thì đóng menu để thấy và chỉnh nút; bấm "Quay về" để tắt chế độ và mở lại menu
    do
        local old = parent:FindFirstChild("7yd7item_MoveBar")
        if old then old:Destroy() end
    end
    local moveGui
    local function exitMoveMode()
        local env = getgenv()
        env.YDI_MoveEditing = false
        Config.MoveOuter = false
        pcall(SaveConfig)
        if moveGui then moveGui:Destroy(); moveGui = nil end
        env.YDI_AutoClosed = true -- bánh xe vẫn đóng khi Cài đặt mở lại
        env.YDI_AutoClosedAt = tick()
        openSettings()
    end
    getgenv().YDI_EnterMove = function()
        local env = getgenv()
        env.YDI_MoveEditing = true
        closeSettings(true)
        if moveGui then moveGui:Destroy() end
        moveGui = mkS("ScreenGui", {
            Name = "7yd7item_MoveBar", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100001,
        }, parent)
        local bar = mkS("Frame", {
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(300, 104),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0,
        }, moveGui)
        mkS("UICorner", {CornerRadius = UDim.new(0, 12)}, bar)
        mkS("UIStroke", {Color = Color3.fromRGB(255, 220, 80), Thickness = 1.5}, bar)
        local function btn(txt, x, w, props)
            props = props or {}
            props.Position = UDim2.fromOffset(x, 8); props.Size = UDim2.fromOffset(w, 36)
            props.BackgroundColor3 = Color3.fromRGB(45, 46, 50); props.BackgroundTransparency = 0.1
            props.Font = Enum.Font.SourceSansBold; props.Text = txt; props.TextColor3 = Color3.new(1, 1, 1)
            props.TextSize = props.TextSize or 22; props.AutoButtonColor = true
            local b = mkS("TextButton", props, bar)
            mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
            return b
        end
        local backB = btn("← " .. stx("moveback"), 8, 112, {TextSize = 20})
        local minus = btn("-", 130, 40)
        local lbl = mkS("TextBox", {
            BackgroundColor3 = Color3.fromRGB(45, 46, 50), BackgroundTransparency = 0.1,
            Position = UDim2.fromOffset(174, 8), Size = UDim2.fromOffset(74, 36), ClearTextOnFocus = false,
            Font = Enum.Font.SourceSansBold, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "--",
            PlaceholderText = "--", PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
        }, bar)
        mkS("UICorner", {CornerRadius = UDim.new(0, 10)}, lbl)
        local plus = btn("+", 252, 40)
        local function ctl() return getgenv().YDI_CamTools end
        local function refresh()
            local c = ctl()
            local sel = c and c.getSel and c.getSel()
            lbl.Text = sel and (tostring(c.getScalePct() or "--") .. "%") or "--"
        end
        local function bump(d)
            local c = ctl()
            local p = c and c.getScalePct and c.getScalePct()
            if p and c.setScalePct then c.setScalePct(p + d) end
            refresh()
        end
        minus.Activated:Connect(function() bump(-5) end)
        plus.Activated:Connect(function() bump(5) end)
        -- hàng 4 mũi tên: dời nút đang chọn (chạm = nhích nhẹ, giữ = chạy liên tục, giữ lâu chạy nhanh hơn)
        do
            local function arrow(txt, x, dx, dy)
                local b = btn(txt, x, 64, {TextSize = 26})
                b.Position = UDim2.fromOffset(x, 58)
                local held = 0
                local function isPress(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
                b.InputBegan:Connect(function(input)
                    if not isPress(input) then return end
                    held = held + 1
                    local my = held
                    task.spawn(function()
                        local c = ctl()
                        if not (c and c.nudge) then return end
                        c.nudge(dx * 3, dy * 3, true)
                        local t0 = os.clock()
                        task.wait(0.35)
                        while held == my and b.Parent do
                            local step = (os.clock() - t0 > 1.5) and 10 or 4
                            c.nudge(dx * step, dy * step, true)
                            task.wait(0.04)
                        end
                    end)
                end)
                b.InputEnded:Connect(function(input)
                    if not isPress(input) then return end
                    held = held + 1
                    local c = ctl()
                    if c and c.save then c.save() end
                end)
            end
            arrow("◀", 10, -1, 0)
            arrow("▲", 82, 0, -1)
            arrow("▼", 154, 0, 1)
            arrow("▶", 226, 1, 0)
        end
        -- chạm vào số % rồi nhập: kích thước nút đang chọn sẽ đúng bằng số đó (50 - 300)
        lbl.FocusLost:Connect(function()
            local c = ctl()
            local n = tonumber((lbl.Text:gsub("%%", "")))
            if n and c and c.setScalePct then c.setScalePct(n) end
            refresh()
        end)
        local c0 = ctl()
        if c0 and c0.setSelCallback then c0.setSelCallback(refresh) end
        refresh()
        backB.Activated:Connect(exitMoveMode)
        pcall(function() getgenv().YDI_ApplyFont(bar) end)
    end


    getgenv().YDI_ToggleItemMenu = function()
        if setGui.Enabled then closeSettings() else openSettings() end
    end
end)()
;(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local CoreGui = game:GetService("CoreGui")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer
    local parent = (gethui and gethui()) or CoreGui

    local old = parent:FindFirstChild("7yd7item_CamTools")
    if old then old:Destroy() end
    pcall(function() RunService:UnbindFromRenderStep("YDICamTools") end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "7yd7item_CamTools"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9000
    gui.Parent = parent

    local WHITE = Color3.new(1, 1, 1)
    local EDIT_COLOR = Color3.fromRGB(255, 220, 80)
    Config.MoveOuter = false -- "Di chuyển nút" (nút ngoài) luôn tắt mỗi lần chạy script
    local function editing() return State.hudEditorActive == true or Config.MoveOuter == true end
    -- kiểu nút ngoài (Cài đặt > Nút ngoài): độ mờ nền tròn đen, độ dày + độ trong của viền trắng
    local function fillOff() return math.clamp((tonumber(Config.OuterFill) or 40) / 100, 0, 1) end
    local function fillOn() return math.clamp(fillOff() - 0.1, 0, 1) end
    local function fillPressed() return math.clamp(fillOff() - 0.25, 0, 1) end
    local styleRefs = {}
    local function getHum()
        local c = player.Character
        return c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
    end

    -- vị trí các nút (lưu theo tỉ lệ màn hình, luôn kẹp trong màn hình để không bị văng ra ngoài)
    local toolBtns, toolDef = {}, {}
    local function savedPos(name, dx, dy)
        local t = Config.CamBtnPos and Config.CamBtnPos[name]
        if t and tonumber(t.x) and tonumber(t.y) then
            return UDim2.fromScale(math.clamp(t.x, 0.03, 0.97), math.clamp(t.y, 0.04, 0.96))
        end
        return UDim2.fromScale(dx, dy)
    end
    local function savePos(name, obj)
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then return end
        local c = obj.AbsolutePosition + obj.AbsoluteSize / 2
        local x, y = math.clamp(c.X / vp.X, 0.03, 0.97), math.clamp(c.Y / vp.Y, 0.04, 0.96)
        obj.Position = UDim2.fromScale(x, y) -- nếu thả ra ngoài màn hình thì kéo lại vào trong
        Config.CamBtnPos = Config.CamBtnPos or {}
        Config.CamBtnPos[name] = {x = x, y = y}
        pcall(SaveConfig)
    end
    -- dùng cho "Đặt lại bố cục nút", "Đưa tất cả nút về giữa màn hình" và mũi tên di chuyển
    getgenv().YDI_CamTools = {
        reset = function()
            Config.CamBtnPos = {}
            Config.CamBtnScale = {}
            for _, o in ipairs(gui:GetChildren()) do
                local sc = o:FindFirstChild("YDI_CamScale")
                if sc then sc.Scale = 1 end
            end
            for n, b in pairs(toolBtns) do
                local d = toolDef[n]
                if b and b.Parent and d then b.Position = UDim2.fromScale(d[1], d[2]) end
                local sc = b and b.Parent and b:FindFirstChild("YDI_CamScale")
                if sc then sc.Scale = 1 end
            end
            pcall(SaveConfig)
        end,
        center = function()
            local names = {}
            for n, b in pairs(toolBtns) do if b and b.Parent then names[#names + 1] = n end end
            table.sort(names)
            local vp = gui.AbsoluteSize
            if vp.X <= 0 or vp.Y <= 0 then return end
            Config.CamBtnPos = {}
            for i, n in ipairs(names) do
                local ox = (i - (#names + 1) / 2) * 70
                local x = math.clamp(0.5 + ox / vp.X, 0.03, 0.97)
                toolBtns[n].Position = UDim2.fromScale(x, 0.5)
                Config.CamBtnPos[n] = {x = x, y = 0.5}
            end
            pcall(SaveConfig)
        end,
    }

    -- ===== Di chuyển nút ngoài (làm giống IFFON1 HUB): chạm = chọn nút, kéo tay thật sự mới di chuyển =====
    local DISPLAY = { Chute = "Bung dù", ChuteDive = "Lao nhanh", TorchThrow = "Ném đuốc", TorchPlant = "Cắm đuốc", TorchColorBtn = "Màu lửa", BinoMark = "Đánh dấu", BinoLens = "Lọc kính", ItemMenu = "Menu vật phẩm", Torch = "Đuốc", BinoView = "Ống nhòm", BinoIn = "Phóng +", BinoOut = "Thu −", BagOpen = "Mở balo", ShiftLock = "Shift Lock", ZoomHold = "Zoom", FreeCam = "Free Cam", FreeUp = "Free Cam ▲", FreeDown = "Free Cam ▼", Aimlock = "Aimlock", NightVision = "Nhìn đêm", Flashlight = "Đèn pin", FaceCam = "Trước mặt", Backpack = "Balo", CamSwitch = "Đổi góc nhìn", Board = "Bảng xếp hạng" }
    local ORANGE = Color3.fromRGB(255, 150, 30)
    local selName, selCallback
    local moveFrames = {}
    local function notifySel() if selCallback then pcall(selCallback, selName) end end
    local function selectTool(name)
        if selName ~= name then selName = name; notifySel() end
    end

    -- chỉ một lần kéo tại một thời điểm; kéo cũ bị kẹt (thả ngoài cửa sổ) thì dọn rồi cho kéo mới
    local activeDrag
    local function endDrag(d)
        if activeDrag ~= d then return end
        activeDrag = nil
        if d.conn then d.conn:Disconnect(); d.conn = nil end
        if d.onEnd then pcall(d.onEnd, d.moved) end
    end
    local function beginDrag(input, onMove, onEnd)
        if activeDrag then
            local a0 = activeDrag
            if a0.input.UserInputState == Enum.UserInputState.End or os.clock() - a0.t0 > 30 then endDrag(a0) else return false end
        end
        local d = {
            input = input, start = input.Position, onMove = onMove, onEnd = onEnd, moved = false,
            isMouse = input.UserInputType == Enum.UserInputType.MouseButton1, acc = Vector2.zero, t0 = os.clock(),
        }
        activeDrag = d
        d.conn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then endDrag(d) end
        end)
        return true
    end
    UIS.InputChanged:Connect(function(input)
        local d = activeDrag
        if not d then return end
        local dx, dy
        if d.isMouse then
            if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then endDrag(d) return end
            if UIS.MouseBehavior == Enum.MouseBehavior.Default then
                dx, dy = input.Position.X - d.start.X, input.Position.Y - d.start.Y
            else -- chuột đang bị khóa giữa màn hình (Shift Lock): chỉ Delta đổi
                d.acc = d.acc + Vector2.new(input.Delta.X, input.Delta.Y)
                dx, dy = d.acc.X, d.acc.Y
            end
        else
            if input ~= d.input then return end
            dx, dy = input.Position.X - d.start.X, input.Position.Y - d.start.Y
        end
        if math.abs(dx) + math.abs(dy) > 6 then d.moved = true end
        if d.moved then pcall(d.onMove, dx, dy) end -- chạm nhẹ (chưa kéo) thì nút đứng yên
    end)
    UIS.InputEnded:Connect(function(input)
        local d = activeDrag
        if not d then return end
        if input == d.input or (d.isMouse and input.UserInputType == Enum.UserInputType.MouseButton1) then endDrag(d) end
    end)

    local function attachEditDrag(obj, name)
        do
            local sc0 = obj:FindFirstChild("YDI_CamScale") or Instance.new("UIScale")
            sc0.Name = "YDI_CamScale"
            sc0.Scale = math.clamp(tonumber(Config.CamBtnScale and Config.CamBtnScale[name]) or 1, 0.5, 3)
            sc0.Parent = obj
        end
        -- khung cam quanh nút khi bật "Di chuyển nút"; nút đang chọn có khung dày + dấu tay
        local mf = Instance.new("Frame")
        mf.Name = "YDI_MoveFrame"
        mf.BackgroundTransparency = 1
        mf.AnchorPoint = Vector2.new(0.5, 0.5)
        mf.Position = UDim2.fromScale(0.5, 0.5)
        mf.Size = UDim2.new(1, 12, 1, 12)
        mf.Visible = false
        mf.Active = false
        mf.ZIndex = obj.ZIndex + 5
        mf.Parent = obj
        Instance.new("UICorner", mf).CornerRadius = UDim.new(1, 0)
        local mst = Instance.new("UIStroke")
        mst.Thickness = 2.5
        mst.Color = ORANGE
        mst.Parent = mf
        local badge = Instance.new("TextLabel")
        badge.Text = "✋"
        badge.Font = Enum.Font.GothamBold
        badge.TextSize = 11
        badge.TextColor3 = WHITE
        badge.BackgroundColor3 = ORANGE
        badge.BorderSizePixel = 0
        badge.Size = UDim2.fromOffset(20, 20)
        badge.AnchorPoint = Vector2.new(1, 0)
        badge.Position = UDim2.new(1, 4, 0, -4)
        badge.Visible = false
        badge.Active = false
        badge.ZIndex = obj.ZIndex + 6
        badge.Parent = obj
        Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
        moveFrames[name] = {mf, mst, badge}

        obj.InputBegan:Connect(function(input)
            if not editing() then return end
            if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local vp = gui.AbsoluteSize
            if vp.X <= 0 or vp.Y <= 0 then return end
            selectTool(name)
            -- vị trí luôn tính theo tỉ lệ màn hình từ chỗ bắt đầu + độ kéo của tay: không bao giờ nhảy lên / lệch chỗ
            local startX, startY = obj.Position.X.Scale, obj.Position.Y.Scale
            beginDrag(input, function(dx, dy)
                obj.Position = UDim2.fromScale(math.clamp(startX + dx / vp.X, 0.03, 0.97), math.clamp(startY + dy / vp.Y, 0.04, 0.96))
            end, function(moved)
                if moved then
                    Config.CamBtnPos = Config.CamBtnPos or {}
                    Config.CamBtnPos[name] = {x = obj.Position.X.Scale, y = obj.Position.Y.Scale}
                    pcall(SaveConfig)
                end
            end)
        end)
    end

    -- cho Cài đặt: nút đang chọn + ô "Cỡ nút"
    do
        local CT = getgenv().YDI_CamTools
        CT.getSel = function() return selName, selName and DISPLAY[selName] or nil end
        CT.getScalePct = function()
            local b = selName and toolBtns[selName]
            local sc = b and b:FindFirstChild("YDI_CamScale")
            return sc and math.floor(sc.Scale * 100 + 0.5) or nil
        end
        CT.setScalePct = function(p)
            p = tonumber(p)
            local b = selName and toolBtns[selName]
            local sc = b and b:FindFirstChild("YDI_CamScale")
            if not (p and sc) then return nil end
            local v = math.clamp(p / 100, 0.5, 3)
            sc.Scale = v
            Config.CamBtnScale = Config.CamBtnScale or {}
            Config.CamBtnScale[selName] = v
            pcall(SaveConfig)
            return math.floor(v * 100 + 0.5)
        end
        CT.setSelCallback = function(fn) selCallback = fn end
        -- dời nút đang chọn bằng mũi tên (dx, dy tính bằng px); noSave = true khi đang giữ nút (lưu khi thả)
        CT.nudge = function(dx, dy, noSave)
            local b = selName and toolBtns[selName]
            if not (b and b.Parent) then return false end
            local vp = gui.AbsoluteSize
            if vp.X <= 0 or vp.Y <= 0 then return false end
            local x = math.clamp(b.Position.X.Scale + dx / vp.X, 0.03, 0.97)
            local y = math.clamp(b.Position.Y.Scale + dy / vp.Y, 0.04, 0.96)
            b.Position = UDim2.fromScale(x, y)
            Config.CamBtnPos = Config.CamBtnPos or {}
            Config.CamBtnPos[selName] = {x = x, y = y}
            if not noSave then pcall(SaveConfig) end
            return true
        end
        CT.save = function() pcall(SaveConfig) end
        -- cho nút nằm ngoài script này (vd. bàn WASD) dùng chung khung cam, kéo dời và chỉnh cỡ
        CT.register = function(name, obj, display, dx, dy)
            DISPLAY[name] = display
            toolBtns[name], toolDef[name] = obj, {dx, dy}
            attachEditDrag(obj, name)
        end
        CT.unregister = function(name)
            toolBtns[name], toolDef[name] = nil, nil
            moveFrames[name] = nil
            if selName == name then selName = nil; notifySel() end
        end
    end

    -- ===== Biểu tượng vẽ bằng khối UI (viền trong suốt, cùng kiểu vòng nút nhảy): kính lúp, máy quay, mũi tên =====
    local iconStrokes, iconSolids, iconTexts = {}, {}, {} -- để đổi độ dày / độ trong theo Cài đặt > Nút ngoài
    local GRAY = Color3.fromRGB(190, 190, 195) -- màu xám duy nhất cho hình nút Đổi góc nhìn / Bảng xếp hạng
    local iconColor = WHITE -- màu đang dùng để vẽ (các hàm vẽ bên dưới đọc biến này)
    local function iconThick()
        return math.clamp(tonumber(Config.OuterRingThick) or 2, 1.5, 4)
    end
    local function iconTrans()
        return math.clamp((tonumber(Config.OuterRingTrans) or 45) / 100, 0, 0.8)
    end
    local function refreshIcons()
        local th, tr = iconThick(), iconTrans()
        for _, s in ipairs(iconStrokes) do
            if s.Parent then s.Thickness = th; s.Transparency = tr end
        end
        for _, r in ipairs(iconSolids) do
            local f = r[1]
            if f.Parent then
                f.BackgroundTransparency = tr
                f.Size = UDim2.new(r[2], 0, 0, math.max(th * 1.2, 2.5))
            end
        end
        for _, t in ipairs(iconTexts) do
            if t.Parent then t.TextTransparency = tr end
        end
    end
    -- khung chứa biểu tượng (vuông, nằm giữa nút, chiếm `scale` bề rộng nút)
    local function iconBox(btn, scale)
        local box = Instance.new("Frame")
        box.Name = "Icon"
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.5)
        box.Size = UDim2.fromScale(scale, scale)
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Active = false
        box.ZIndex = btn.ZIndex + 3
        box.Parent = btn
        return box
    end
    -- hình rỗng chỉ có viền (tròn: round = true, hoặc bo góc theo px)
    local function outlineShape(parent, x, y, w, h, round, cornerPx)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromScale(x, y)
        f.Size = UDim2.fromScale(w, h)
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = parent.ZIndex
        f.Parent = parent
        local c = Instance.new("UICorner")
        c.CornerRadius = round and UDim.new(1, 0) or UDim.new(0, cornerPx or 3)
        c.Parent = f
        local s = Instance.new("UIStroke")
        s.Color = iconColor
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = f
        iconStrokes[#iconStrokes + 1] = s
        return f
    end
    -- thanh đặc (tay cầm, cánh mũi tên...): chiều dài theo tỉ lệ, độ dày theo px
    local function solidBar(parent, x, y, len, rot)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromScale(x, y)
        f.Size = UDim2.new(len, 0, 0, 3)
        f.Rotation = rot or 0
        f.BackgroundColor3 = iconColor
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = parent.ZIndex
        f.Parent = parent
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        iconSolids[#iconSolids + 1] = {f, len}
        return f
    end
    -- kính lúp: vòng tròn + tay cầm chéo
    local function drawMagnifier(btn)
        local box = iconBox(btn, 0.5)
        outlineShape(box, 0.087 + 0.31, 0.087 + 0.31, 0.62, 0.62, true)   -- kính (hình gốc)
        solidBar(box, 0.7645, 0.7645, 0.42, 45)                            -- tay cầm (hình gốc)
        solidBar(box, 0.397, 0.397, 0.28, 0)                               -- dấu + (zoom) nằm trong một vòng kính duy nhất
        solidBar(box, 0.397, 0.397, 0.28, 90)
        refreshIcons()
        return box
    end
    -- máy quay: thân bo góc + ống kính tròn + cục nhô phía trên + chấm nhỏ
    local function drawCamera(btn)
        local box = iconBox(btn, 0.54)
        outlineShape(box, 0.5, 0.58, 1, 0.72, false, 4)           -- thân máy (hình gốc)
        solidBar(box, 0.30, 0.16, 0.30, 0)                         -- cục nhô trên thân (hình gốc)
        outlineShape(box, 0.5, 0.58, 0.42, 0.42 * 1, true)         -- ống kính (hình gốc)
        outlineShape(box, 0.5, 0.58, 0.26, 0.26, true)             -- vòng trong của ống kính
        solidBar(box, 0.455, 0.535, 0.05, 0)                       -- điểm sáng trên ống kính
        solidBar(box, 0.79, 0.16, 0.14, 0)                         -- nút chụp trên thân
        outlineShape(box, 0.85, 0.36, 0.07, 0.07, true)            -- đèn flash nhỏ
        refreshIcons()
        return box
    end
    -- mũi tên lên / xuống kiểu "V" (hai thanh chéo)
    local function drawChevron(btn, up)
        local box = iconBox(btn, 0.5)
        solidBar(box, 0.323, 0.477 + (up and 0 or 0.046), 0.5, up and -45 or 45)
        solidBar(box, 0.677, 0.477 + (up and 0 or 0.046), 0.5, up and 45 or -45)
        refreshIcons()
        return box
    end

    -- Đổi góc nhìn nhanh: máy quay giống Free Cam ở giữa, hai mũi tên tròn cong bao quanh
    -- (mũi tên trái ở cung trên, mũi tên phải ở cung dưới), tất cả màu xám
    local function drawCamSwitch(btn)
        local prev = iconColor
        iconColor = GRAY
        local box = iconBox(btn, 0.74)
        -- máy quay (to, chiếm gần hết vòng) ; hai mũi tên cong chỉ lớn hơn máy quay một chút
        outlineShape(box, 0.5, 0.53, 0.58, 0.36, false, 3)   -- thân máy
        solidBar(box, 0.37, 0.33, 0.18, 0)                    -- cục nhô trên thân
        outlineShape(box, 0.5, 0.53, 0.24, 0.24, true)        -- ống kính
        outlineShape(box, 0.5, 0.53, 0.12, 0.12, true)        -- vòng trong ống kính
        -- hai cung tròn có đầu mũi tên
        local R, CX, CY = 0.43, 0.5, 0.5
        local function pt(deg)
            local r = math.rad(deg)
            return CX + R * math.cos(r), CY + R * math.sin(r)
        end
        local function line(x1, y1, x2, y2, extra)
            local dx, dy = x2 - x1, y2 - y1
            solidBar(box, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + (extra or 0), math.deg(math.atan2(dy, dx)))
        end
        local function arrowArc(a0, a1)
            local N = 12
            local px, py = pt(a0)
            for i = 1, N do
                local x, y = pt(a0 + (a1 - a0) * i / N)
                line(px, py, x, y, 0.02)
                px, py = x, y
            end
            local th = math.rad(a1)
            local sgn = (a1 > a0) and 1 or -1
            local dx, dy = -math.sin(th) * sgn, math.cos(th) * sgn -- hướng đi tại đầu mũi tên
            local ex, ey = pt(a1)
            for _, ang in ipairs({40, -40}) do
                local c, sn = math.cos(math.rad(ang)), math.sin(math.rad(ang))
                local bx, by = -dx, -dy
                line(ex, ey, ex + (bx * c - by * sn) * 0.17, ey + (bx * sn + by * c) * 0.17)
            end
        end
        arrowArc(-12, -168)  -- cung trên: đi từ phải sang trái, mũi tên ở bên trái
        arrowArc(168, 12)    -- cung dưới: đi từ trái sang phải, mũi tên ở bên phải
        iconColor = prev
        refreshIcons()
        return box
    end
    -- Bảng xếp hạng: 3 hình chữ nhật như bục đứng top 1 / 2 / 3, có ngôi sao trên top 1, tất cả màu xám
    local function drawBoard(btn)
        local prev = iconColor
        iconColor = GRAY
        local box = iconBox(btn, 0.58)
        outlineShape(box, 0.50, 0.74, 0.30, 0.52, false, 2)   -- top 1 (giữa, cao nhất)
        outlineShape(box, 0.16, 0.81, 0.30, 0.38, false, 2)   -- top 2 (trái)
        outlineShape(box, 0.84, 0.87, 0.30, 0.26, false, 2)   -- top 3 (phải, thấp nhất)
        local star = Instance.new("TextLabel")
        star.Name = "Star"
        star.AnchorPoint = Vector2.new(0.5, 0.5)
        star.Position = UDim2.fromScale(0.5, 0.2)
        star.Size = UDim2.fromScale(0.44, 0.44)
        star.BackgroundTransparency = 1
        star.Text = "★"
        star.Font = Enum.Font.GothamBold
        star.TextScaled = true
        star.TextColor3 = GRAY
        star.Active = false
        star.ZIndex = box.ZIndex
        star.Parent = box
        iconTexts[#iconTexts + 1] = star
        iconColor = prev
        refreshIcons()
        return box
    end

    local DEFAULT_TOOL_SIZE = 80 -- cỡ mặc định của nút ngoài khi mới vào chơi
    -- nút tròn giống nút nhảy của Roblox: nền tối trong suốt + viền sáng; hỗ trợ bấm (onTap) và giữ (onHold/onRelease)
    local function makeTool(name, text, dx, dy, o)
        o = o or {}
        local sz = o.size or DEFAULT_TOOL_SIZE
        local b = Instance.new("TextButton")
        b.Name = name
        b.AnchorPoint = Vector2.new(0.5, 0.5)
        b.Position = savedPos(name, dx, dy)
        b.Size = UDim2.fromOffset(sz, sz)
        b.BackgroundColor3 = Color3.new(0, 0, 0)
        b.BackgroundTransparency = 0.4
        b.AutoButtonColor = false
        b.Text = (o.image or o.draw) and "" or text
        b.Font = Enum.Font.GothamBold
        b.TextColor3 = WHITE
        b.TextTransparency = 0.1
        b.TextSize = o.textSize or 13
        b.TextWrapped = true
        b.Visible = false
        b.Parent = gui
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        local st = getgenv().YDI_JumpStyle(b, {thick = 1.5, inset = 0.82, fill = 0.3, ringTrans = 0.35}) -- vòng trắng nằm trong, giống nút nhảy Roblox
        styleRefs[#styleRefs + 1] = {b, st}
        local before = {}
        for _, c in ipairs(b:GetChildren()) do before[c] = true end
        local icon
        if o.image then
            icon = Instance.new("ImageLabel")
            icon.Name = "Icon"
            icon.AnchorPoint = Vector2.new(0.5, 0.5)
            icon.Position = UDim2.fromScale(0.5, 0.5)
            icon.Size = UDim2.fromScale(0.62, 0.62)
            icon.BackgroundTransparency = 1
            icon.Image = o.image
            icon.ImageTransparency = 0.1
            icon.Active = false
            icon.Parent = b
        elseif o.draw then
            icon = o.draw(b)
        end
        for _, c in ipairs(b:GetChildren()) do
            if not before[c] and c:IsA("GuiObject") then c:SetAttribute("YDIArt", true) end
        end
        toolBtns[name], toolDef[name] = b, {dx, dy}
        attachEditDrag(b, name)

        local active, holding
        b.InputBegan:Connect(function(input)
            if editing() then return end
            if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            active = input
            b.BackgroundTransparency = fillPressed()
            if o.onHold then
                holding = true
                o.onHold()
            end
        end)
        UIS.InputEnded:Connect(function(input)
            if not active then return end
            if input ~= active and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            active = nil
            if not o.keepFill then b.BackgroundTransparency = fillOff() end
            if holding then
                holding = false
                if o.onRelease then o.onRelease() end
            elseif o.onTap and not editing() then
                o.onTap()
            end
        end)
        return b, st, icon
    end


    local NV = {on = false} -- nhìn đêm
    local fc = {on = false}
    -- ===== Nhìn đêm: xanh lá / trắng / nhiệt độ. Chỉ nhiệt độ thấy người xuyên tường =====
    do
        if getgenv().YDI_NVStop then pcall(getgenv().YDI_NVStop) end -- chạy lại script: trả ánh sáng cũ trước
        local Lighting = game:GetService("Lighting")
        local Players = game:GetService("Players")
        -- grain = màu hạt, strength = độ rõ của hạt, wash = lớp màu phủ mỏng (alpha càng gần 1 càng nhạt)
        local PRESET = {
            green = {
                ambient = Color3.fromRGB(130, 130, 130), grain = Color3.fromRGB(170, 255, 170), strength = 0.3,
                wash = Color3.fromRGB(0, 255, 40), washAlpha = 0.9,
                cc = {TintColor = Color3.fromRGB(105, 255, 120), Saturation = -1, Contrast = 0.3, Brightness = 0.06},
            },
            white = {
                ambient = Color3.fromRGB(135, 135, 135), grain = Color3.fromRGB(215, 220, 225), strength = 0.3,
                wash = Color3.fromRGB(170, 200, 255), washAlpha = 0.94,
                cc = {TintColor = Color3.fromRGB(200, 206, 214), Saturation = -1, Contrast = 0.35, Brightness = 0.04},
            },
            -- nhiệt độ không dùng ColorCorrection (tránh làm mất màu nóng của người): nền tối xanh tím
            thermal = {
                ambient = Color3.fromRGB(90, 60, 200), grain = Color3.fromRGB(190, 170, 255), strength = 0.55,
                wash = Color3.fromRGB(25, 0, 140), washAlpha = 0.78,
            },
        }
        local screen, wash, vignette, grain, cc, hotFolder
        local marks, saved, applied = {}, {}, {}
        local RunService = game:GetService("RunService")
        local rng = Random.new()
        local layers, dotList, layerNow = {}, {}, 1 -- dự phòng khi không nạp được ảnh: 3 lớp hạt thay nhau hiện
        local noise                                  -- ảnh nhiễu lát kín màn hình (kiểu Evade)
        local NOISE = 256                            -- cạnh ô nhiễu; 1 điểm ảnh = 1 hạt
        local DOTS = 1200                            -- số hạt mỗi lớp khi phải dùng cách dự phòng
        local hud = {}                               -- chữ + khung kiểu máy quay

        -- đổi ánh sáng nhưng nhớ giá trị gốc (kể cả khi game tự đổi ngày / đêm trong lúc đang bật)
        local function setLight(prop, value)
            local now = Lighting[prop]
            if saved[prop] == nil or now ~= applied[prop] then saved[prop] = now end
            Lighting[prop] = value
            applied[prop] = Lighting[prop]
        end

        -- đổi thuộc tính của hiệu ứng có sẵn trong game, nhớ giá trị gốc để trả lại
        local held = {}
        local function hold(obj, prop, value)
            local h = held[obj]
            if not h then h = {}; held[obj] = h end
            local r = h[prop]
            local now = obj[prop]
            if not r then
                r = {orig = now}; h[prop] = r
            elseif now ~= r.set then
                r.orig = now
            end
            obj[prop] = value
            r.set = obj[prop]
        end
        local function releaseAll()
            for obj, h in pairs(held) do
                for prop, r in pairs(h) do
                    pcall(function() if obj[prop] == r.set then obj[prop] = r.orig end end)
                end
            end
            held = {}
        end
        -- game kinh dị hay làm tối bằng bộ lọc màu, khói đen, sương đen: tắt hết khi đang nhìn đêm
        local function unDark()
            local cam = Workspace.CurrentCamera
            for _, box in ipairs({Lighting, cam}) do
                for _, e in ipairs(box and box:GetChildren() or {}) do
                    if (e:IsA("ColorCorrectionEffect") and e ~= cc) or e:IsA("BlurEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                        hold(e, "Enabled", false)
                    elseif e:IsA("Atmosphere") then
                        hold(e, "Density", 0)
                        hold(e, "Haze", 0)
                    end
                end
            end
            if (tonumber(Config.ViewFar) or 0) <= 0 then
                if Config.NightMode == "thermal" then
                    hold(Lighting, "FogStart", 100000)
                    hold(Lighting, "FogEnd", 100000)
                else -- sương xám rất loãng: xa chỉ tối hơn gần một chút, không đen
                    local b = math.clamp(tonumber(Config.NightBright) or 50, 0, 100) / 100
                    local g = 50 + 60 * b
                    hold(Lighting, "FogColor", Color3.fromRGB(g, g, g))
                    hold(Lighting, "FogStart", 40 + 60 * b)
                    hold(Lighting, "FogEnd", 1200 + 1600 * b)
                end
            end
            hold(Lighting, "GlobalShadows", false)
            local water = Workspace:FindFirstChildOfClass("Terrain")
            if water then
                hold(water, "WaterTransparency", 1)
                hold(water, "WaterReflectance", 0)
            end
        end

        local function new(class, props, parent)
            local o = Instance.new(class)
            for k, v in pairs(props) do o[k] = v end
            o.Parent = parent
            return o
        end

        local lamp
        local function buildLamp()
            lamp = new("Part", {
                Name = "YDI_NightLamp", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Anchored = true,
                CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
            }, nil)
            new("PointLight", {Range = 60, Shadows = false}, lamp)
            new("SpotLight", {Range = 60, Angle = 120, Face = Enum.NormalId.Front, Shadows = false}, lamp)
        end
        local function moveLamp(on, bright)
            local cam = Workspace.CurrentCamera
            if not cam or not lamp then return end
            lamp.Parent = on and cam or nil
            if not on then return end
            -- đặt đèn phía TRƯỚC nhân vật: soi cảnh vật mà không làm lưng nhân vật cháy trắng
            local look = cam.CFrame.LookVector
            local char = Players.LocalPlayer.Character
            local head = char and char:FindFirstChild("Head")
            -- đèn treo phía trên, hơi trước đầu nhân vật: sáng nhất quanh mình, xa dần thì tắt
            local from = head and head.Position or cam.CFrame.Position
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.01 then flat = flat.Unit end
            -- đèn nằm phía trước, chiếu ra xa và xuống đất: đất gần sáng mà người không bị rọi thẳng
            local ahead = flat * 5 + Vector3.new(0, 4, 0)
            local params = RaycastParams.new()
            params.FilterDescendantsInstances = {char, cam}
            params.FilterType = Enum.RaycastFilterType.Exclude
            local hit = Workspace:Raycast(from, ahead, params)
            if hit then ahead = ahead * (math.max((hit.Position - from).Magnitude - 0.5, 0) / ahead.Magnitude) end -- không xuyên tường / trần
            lamp.CFrame = CFrame.lookAt(from + ahead, from + ahead + flat + Vector3.new(0, -0.6, 0))
            for _, light in ipairs(lamp:GetChildren()) do
                local point = light:IsA("PointLight")
                light.Brightness = point and (0.15 + 0.3 * bright) or (0.5 + bright)
                light.Range = point and 30 or 60
            end
        end

        -- game kinh dị hay phủ ảnh / khung đen kín màn hình: ẩn tạm (chừa lại bảng có chữ hoặc nút bấm)
        local function hideOverlays()
            local cam = Workspace.CurrentCamera
            local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if not cam or not pg then return end
            local view = cam.ViewportSize
            for _, g in ipairs(pg:GetDescendants()) do
                local dark = false
                if g:IsA("ImageLabel") then
                    dark = g.Image ~= "" and g.ImageTransparency < 0.98
                        and g.ImageColor3.R + g.ImageColor3.G + g.ImageColor3.B < 2.95
                        or g.Name:lower():find("vignette") ~= nil or g.Name:lower():find("dark") ~= nil
                elseif g:IsA("Frame") then
                    local c = g.BackgroundColor3
                    dark = g.BackgroundTransparency < 0.98 and c.R + c.G + c.B < 0.6
                end
                if dark and g.Visible and g.AbsoluteSize.X >= view.X * 0.9 and g.AbsoluteSize.Y >= view.Y * 0.8
                    and not g:FindFirstChildWhichIsA("GuiButton", true) and not g:FindFirstChildWhichIsA("TextLabel", true) then
                    hold(g, "Visible", false)
                end
            end
        end

        -- tự vẽ ảnh PNG nhiễu hạt (không cần ID ảnh), lưu 1 lần rồi dùng lại
        local function makeNoisePng()
            local crcT = {}
            for i = 0, 255 do
                local c = i
                for _ = 1, 8 do
                    c = bit32.band(c, 1) == 1 and bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) or bit32.rshift(c, 1)
                end
                crcT[i] = c
            end
            local function be(n)
                return string.char(bit32.extract(n, 24, 8), bit32.extract(n, 16, 8), bit32.extract(n, 8, 8), bit32.extract(n, 0, 8))
            end
            local function chunk(kind, data)
                local body, c = kind .. data, 0xFFFFFFFF
                for i = 1, #body do
                    c = bit32.bxor(crcT[bit32.band(bit32.bxor(c, string.byte(body, i)), 255)], bit32.rshift(c, 8))
                end
                return be(#data) .. body .. be(bit32.bxor(c, 0xFFFFFFFF))
            end
            local r = Random.new(7)
            local rows = {}
            for y = 1, NOISE do
                local px = {"\0"} -- byte lọc của hàng
                for x = 1, NOISE do
                    local v = r:NextNumber()
                    if v < 0.24 then -- hạt sáng (sẽ nhuộm theo màu chế độ)
                        px[#px + 1] = string.char(255, 255, 255, r:NextInteger(90, 255))
                    elseif v < 0.42 then -- hạt tối
                        px[#px + 1] = string.char(0, 0, 0, r:NextInteger(80, 210))
                    else
                        px[#px + 1] = "\0\0\0\0"
                    end
                end
                rows[y] = table.concat(px)
            end
            local raw = table.concat(rows)
            local a, b = 1, 0
            for i = 1, #raw do
                a = (a + string.byte(raw, i)) % 65521
                b = (b + a) % 65521
            end
            local z = {"\120\1"} -- zlib, các khối không nén
            for i = 1, #raw, 65535 do
                local part = string.sub(raw, i, i + 65534)
                local n = #part
                local last = i + 65535 > #raw and 1 or 0
                z[#z + 1] = string.char(last, n % 256, n // 256, 255 - n % 256, 255 - n // 256) .. part
            end
            z[#z + 1] = be(b * 65536 + a)
            return "\137PNG\13\10\26\10" .. chunk("IHDR", be(NOISE) .. be(NOISE) .. "\8\6\0\0\0")
                .. chunk("IDAT", table.concat(z)) .. chunk("IEND", "")
        end
        local noiseAsset
        local function noiseImage()
            if noiseAsset then return noiseAsset end
            local asset = getcustomasset or getsynasset
            if not (asset and writefile) then return nil end
            pcall(function()
                local path = "7yd7/Assets/nv_grain_v1.png"
                if not (isfile and isfile(path)) then
                    if makefolder and isfolder then
                        if not isfolder("7yd7") then makefolder("7yd7") end
                        if not isfolder("7yd7/Assets") then makefolder("7yd7/Assets") end
                    end
                    writefile(path, makeNoisePng())
                end
                noiseAsset = asset(path)
            end)
            return noiseAsset
        end

        local function build()
            local host = (gethui and gethui()) or game:GetService("CoreGui")
            screen = new("ScreenGui", {Name = "YDI_NightVision", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = -10}, nil)
            pcall(function() screen.ScreenInsets = Enum.ScreenInsets.None end)
            wash = new("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundTransparency = 0.7, Active = false, Visible = false}, screen)

            -- hạt nhỏ, dày, phủ kín toàn màn hình
            grain = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false}, screen)
            layers, dotList, layerNow, noise = {}, {}, 1, nil
            local image = noiseImage()
            if image then
                noise = new("ImageLabel", {
                    Size = UDim2.new(1, NOISE, 1, NOISE), BackgroundTransparency = 1, Active = false, Image = image,
                    ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(NOISE, NOISE),
                }, grain)
                pcall(function() noise.ResampleMode = Enum.ResamplerMode.Pixelated end)
            else -- máy không hỗ trợ ảnh tự tạo: dùng chấm 1px như cũ nhưng dày hơn
                local gx = math.ceil(math.sqrt(DOTS * 2))
                local gy = math.ceil(DOTS / gx)
                for i = 1, 3 do
                    local layer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false, Visible = i == 1}, grain)
                    layers[i] = layer
                    for x = 0, gx - 1 do
                        for y = 0, gy - 1 do
                            local f = new("Frame", {
                                Position = UDim2.fromScale((x + rng:NextNumber()) / gx, (y + rng:NextNumber()) / gy),
                                Size = UDim2.fromOffset(1, 1), BorderSizePixel = 0, Active = false,
                            }, layer)
                            dotList[#dotList + 1] = {f = f, dark = rng:NextInteger(1, 4) == 1, alpha = rng:NextNumber(0.5, 1)}
                        end
                    end
                end
            end

            -- viền tối: 4 cạnh mờ dần, chỗ giao nhau ở 4 góc tối nhất
            vignette = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false}, screen)
            local function edge(anchor, size, rot)
                local f = new("Frame", {
                    AnchorPoint = anchor, Position = UDim2.fromScale(anchor.X, anchor.Y), Size = size,
                    BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Active = false,
                }, vignette)
                new("UIGradient", {
                    Rotation = rot,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.45), NumberSequenceKeypoint.new(1, 1),
                    }),
                }, f)
            end
            edge(Vector2.new(0, 0), UDim2.fromScale(0.34, 1), 0)
            edge(Vector2.new(1, 0), UDim2.fromScale(0.34, 1), 180)
            edge(Vector2.new(0, 0), UDim2.fromScale(1, 0.38), 90)
            edge(Vector2.new(0, 1), UDim2.fromScale(1, 0.38), 270)

            -- khung ngắm máy quay
            local white = Color3.fromRGB(245, 245, 245)
            local view = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false, ZIndex = 5}, screen)
            -- ax, ay: 0 = mép trái/trên, 1 = mép phải/dưới; dx, dy: cách mép bao nhiêu
            local function at(ax, ay, dx, dy)
                return UDim2.new(ax, ax == 1 and -dx or (ax == 0 and dx or 0), ay, ay == 1 and -dy or (ay == 0 and dy or 0))
            end
            local function bar(ax, ay, w, h)
                return new("Frame", {
                    AnchorPoint = Vector2.new(ax, ay), Position = at(ax, ay, 10, 8), Size = UDim2.fromOffset(w, h),
                    BackgroundColor3 = white, BackgroundTransparency = 0.2, BorderSizePixel = 0, Active = false,
                }, view)
            end
            for _, c in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
                bar(c[1], c[2], 34, 2)
                bar(c[1], c[2], 2, 34)
            end
            bar(0.5, 0.5, 18, 1)
            bar(0.5, 0.5, 1, 18)
            local function text(ax, ay, dx, dy, str, size, color)
                return new("TextLabel", {
                    AnchorPoint = Vector2.new(ax, ay), Position = at(ax, ay, dx, dy), Size = UDim2.fromOffset(220, 22),
                    BackgroundTransparency = 1, Active = false, Font = Enum.Font.RobotoMono, Text = str, TextSize = size or 17,
                    TextColor3 = color or white, TextStrokeTransparency = 0, TextStrokeColor3 = Color3.new(0, 0, 0),
                    ZIndex = 6,
                    TextXAlignment = ax == 0 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
                }, view)
            end
            hud.rec = text(0, 0, 20, 50, "● REC", 20, Color3.fromRGB(255, 60, 60))
            hud.time = text(0, 0, 20, 74, "00:00:00", 18)
            hud.mode = text(1, 0, 20, 70, "NIGHT SHOT", 18)
            text(1, 0, 20, 94, "BAT [|||| ]")
            text(0, 1, 20, 58, "HD 1080P  60FPS")
            hud.date = text(0, 1, 20, 34, "")
            hud.zoom = text(1, 1, 70, 46, "ZOOM x1.0")
            text(1, 1, 70, 22, "ISO AUTO  F1.8")
            hud.start, hud.sec = os.clock(), -1
            screen.Parent = host

            cc = new("ColorCorrectionEffect", {Name = "YDI_NightVision", Enabled = false}, Lighting)
            hotFolder = new("Folder", {Name = "YDI_Thermal"}, host)
        end

        local function clearMarks()
            for _, h in pairs(marks) do h:Destroy() end
            marks = {}
        end

        -- Roblox chỉ hiện tối đa 31 Highlight cùng lúc nên ưu tiên người gần nhất
        local function updateMarks()
            local cam = Workspace.CurrentCamera
            if not cam then return end
            local list = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                local char = plr.Character
                if plr ~= Players.LocalPlayer and char and char.Parent then
                    list[#list + 1] = {plr = plr, char = char, d = (char:GetPivot().Position - cam.CFrame.Position).Magnitude}
                end
            end
            table.sort(list, function(a, b) return a.d < b.d end)
            local seen = {}
            for i = 1, math.min(#list, 31) do
                local e = list[i]
                local h = marks[e.plr]
                if not h then
                    h = new("Highlight", {
                        FillColor = Color3.fromRGB(255, 140, 0), FillTransparency = 0,
                        OutlineColor = Color3.fromRGB(255, 245, 90), OutlineTransparency = 0,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, -- xuyên tường
                    }, hotFolder)
                    marks[e.plr] = h
                end
                h.Adornee = e.char
                seen[e.plr] = true
            end
            for plr, h in pairs(marks) do
                if not seen[plr] then h:Destroy(); marks[plr] = nil end
            end
        end

        local shown
        local function pct(key, default)
            return math.clamp(tonumber(Config[key]) or default, 0, 100) / 100
        end
        local function applyMode()
            local mode = PRESET[Config.NightMode] and Config.NightMode or "green"
            local p = PRESET[mode]
            local power, bright, dots = pct("NightPower", 60), pct("NightBright", 50), pct("NightGrain", 50)
            local thermal = mode == "thermal"

            local white = mode == "white"
            local a = thermal and (90 + 165 * bright) or (100 + 100 * bright)
            setLight("Ambient", thermal and Color3.fromRGB(a * 0.55, a * 0.4, a) or Color3.fromRGB(a, a, a))
            setLight("OutdoorAmbient", thermal and Color3.fromRGB(a * 0.55, a * 0.4, a) or Color3.fromRGB(a, a, a))
            setLight("Brightness", thermal and (1 + 3 * bright) or (0.5 + bright))
            setLight("ExposureCompensation", (thermal and 1.6 or white and 0.15 or 0.5) * bright)
            unDark()
            moveLamp(not thermal, bright)

            local key = string.format("%s %.2f %.2f %.2f", mode, power, bright, dots)
            if key == shown then return end
            shown = key
            cc.Enabled = p.cc ~= nil
            if p.cc then
                cc.TintColor = Color3.new(1, 1, 1):Lerp(p.cc.TintColor, power)
                cc.Saturation = -power * (white and 0.45 or 1)
                cc.Contrast = -0.15 * power -- tương phản âm: nâng chỗ tối lên, hạ chỗ chói xuống
                cc.Brightness = white and 0 or (0.04 * bright)
            end
            wash.BackgroundColor3 = p.wash
            wash.Visible = true -- lớp phủ mỏng: chỗ đen kịt sáng lên, chỗ sáng gần như giữ nguyên
            if thermal then
                wash.BackgroundTransparency = 1 - (1 - p.washAlpha) * power
            else
                wash.BackgroundColor3 = white and Color3.fromRGB(125, 130, 140) or Color3.fromRGB(70, 160, 80)
                wash.BackgroundTransparency = 0.94 - 0.1 * bright
            end
            vignette.Visible = true
            for _, edge in ipairs(vignette:GetChildren()) do edge.BackgroundTransparency = 0 end -- bóng đen quanh viền, 4 góc tối nhất
            grain.Visible = dots > 0
            if noise then
                noise.ImageColor3 = p.grain
                noise.ImageTransparency = 1 - math.min(dots * 1.3, 1) * 0.85
            end
            for _, d in ipairs(dotList) do
                d.f.BackgroundColor3 = d.dark and Color3.new(0, 0, 0) or p.grain
                d.f.BackgroundTransparency = 1 - math.min(dots * 1.4, 1) * d.alpha
            end
            hud.mode.Text = thermal and "THERMAL" or white and "NIGHT B&W" or "NIGHT SHOT"
            if not thermal then clearMarks() end
        end

        function NV.paint()
            if NV.btn then NV.btn.BackgroundTransparency = NV.on and fillOn() or fillOff() end
        end

        function NV.stop()
            if not NV.on then return end
            NV.on = false
            RunService:UnbindFromRenderStep("YDINightVision")
            for prop, v in pairs(saved) do
                if Lighting[prop] == applied[prop] then Lighting[prop] = v end
            end
            saved, applied, shown = {}, {}, nil
            releaseAll()
            if lamp then lamp:Destroy() lamp = nil end
            clearMarks()
            if screen then screen:Destroy() end
            if cc then cc:Destroy() end
            if hotFolder then hotFolder:Destroy() end
            NV.paint()
        end

        function NV.start()
            if NV.on then return end
            build()
            buildLamp()
            NV.on = true
            applyMode()
            NV.paint()
            -- chạy ngay trước khi vẽ khung hình: game có đổi ánh sáng liên tục cũng không bị nhấp nháy
            local nextGrain, nextMarks, nextGui = 0, 0, 0
            RunService:BindToRenderStep("YDINightVision", Enum.RenderPriority.Last.Value + 1, function()
                if not gui.Parent then NV.stop() return end
                applyMode()
                local now = os.clock()
                if now >= nextGrain then
                    nextGrain = now + 1 / 24
                    if noise then -- xê dịch ngẫu nhiên nên hạt "sôi" liên tục
                        noise.Position = UDim2.fromOffset(-rng:NextInteger(0, NOISE - 1), -rng:NextInteger(0, NOISE - 1))
                    else
                        layers[layerNow].Visible = false
                        layerNow = layerNow % #layers + 1
                        layers[layerNow].Visible = true
                    end
                end
                local sec = math.floor(now - hud.start)
                if sec ~= hud.sec then
                    hud.sec = sec
                    hud.time.Text = string.format("%02d:%02d:%02d", sec // 3600, sec // 60 % 60, sec % 60)
                    hud.date.Text = os.date("%d/%m/%Y  %H:%M")
                end
                hud.rec.Visible = now % 1 < 0.6
                local cam = Workspace.CurrentCamera
                if cam then hud.zoom.Text = string.format("ZOOM x%.1f", 70 / math.max(cam.FieldOfView, 1)) end
                if now >= nextGui then
                    nextGui = now + 0.5
                    pcall(hideOverlays)
                end
                if Config.NightMode == "thermal" and now >= nextMarks then
                    nextMarks = now + 0.3
                    updateMarks()
                end
            end)
        end
        getgenv().YDI_NVStop = NV.stop

        -- ===== Kính nhìn đêm là vật phẩm: cầm lên là tự đeo, bấm lại vật phẩm để tháo =====
        ;(function()
            if getgenv().YDI_Goggles then pcall(getgenv().YDI_Goggles.destroy) end
            local G = {}
            getgenv().YDI_Goggles = G
            local RunService = game:GetService("RunService")
            local TweenService = game:GetService("TweenService")
            local plr = game:GetService("Players").LocalPlayer
            local tool, held, seq = nil, false, 0
            local worn, wornInfo, wornConn, flip = nil, nil, nil, 1
            local anim, animConn, joints, ghost, overlay
            NV.worn = false

            -- ===== Máng đồ ngoài ba lô: đồ còn nằm trong balo thì treo ngoài ba lô (chỉ mình bạn thấy) =====
            local W = {items = {}}
            getgenv().YDI_Waist = W
            function W.side(key) -- "bag" hoặc nil (tắt / chưa đeo ba lô)
                local bag = getgenv().YDI_Bag
                if Config[key] == "bag" and bag and bag.worn() then return "bag" end
            end
            function W.spot(_, id)
                local bag = getgenv().YDI_Bag
                if bag then return bag.hang(id) end
            end
            function W.goggles() -- mắt kính quay ra sau, chúc xuống
                return CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-20), 0, 0) * CFrame.new(0, -0.05, 0.1)
            end
            function W.clear(id)
                local e = W.items[id]
                if e then e.model:Destroy() W.items[id] = nil end
            end
            function W.set(id, side, sig, rot, build) -- side = nil thì cất; sig đổi thì dựng lại
                local torso, at
                if side then torso, at = W.spot(side, id) end
                if not torso then W.clear(id) return end
                local bag = side == "bag" and getgenv().YDI_Bag
                sig = sig .. side .. (bag and bag.sig() or "")
                local e = W.items[id]
                if e and e.sig == sig and e.torso == torso and e.model.Parent == torso.Parent then return end
                W.clear(id)
                local model = Instance.new("Model")
                model.Name = "YDI_Waist_" .. id
                local handle = build(model)
                handle.CFrame = torso.CFrame * at * rot
                local w = Instance.new("Weld")
                w.Part0, w.Part1, w.C0 = torso, handle, at * rot
                w.Parent = handle
                model.Parent = torso.Parent
                W.items[id] = {model = model, sig = sig, torso = torso}
            end

            -- {id, tên, màu mắt, các chi tiết}; chi tiết = {hình (0 khối, 1 trụ, 2 cầu), cỡ x,y,z, vị trí x,y,z, xoay x,y,z, màu, chất liệu, lật được, là mắt kính}
            G.SKINS = {
                {"bonong", "Bốn Ống", "4C9A2C", {
                    {0,0.56,0.27,0.24,-0.284,0.19,-0.71,0,0.09,0,"34373A",0,1,0}, {0,0.6,0.11,0.29,-0.29,0.37,-0.72,0,0.09,0,"222427",0,1,0}, {1,0.1,0.27,0.27,-0.155,0.14,-0.85,0,1.571,0,"34373A",0,1,0},
                    {1,0.2,0.3,0.3,-0.155,0.14,-1,0,1.571,0,"222427",1,1,0}, {1,0.06,0.33,0.33,-0.155,0.14,-1.13,0,1.571,0,"45494D",1,1,0}, {0,0.035,0.025,0.17,-0.005,0.14,-1,0,0,-1.571,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,-0.025,0.215,-1,0,0,-1.047,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.08,0.27,-1,0,0,-0.524,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.155,0.29,-1,0,0,0,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,-0.23,0.27,-1,0,0,0.524,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.285,0.215,-1,0,0,1.047,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.305,0.14,-1,0,0,1.571,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,-0.285,0.065,-1,0,0,2.094,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.23,0.01,-1,0,0,2.618,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.155,-0.01,-1,0,0,3.142,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,-0.08,0.01,-1,0,0,-2.618,"45494D",0,1,0}, {0,0.035,0.025,0.17,-0.025,0.065,-1,0,0,-2.094,"45494D",0,1,0}, {1,0.012,0.288,0.288,-0.155,0.14,-1.164,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.238,0.238,-0.155,0.14,-1.174,0,1.571,0,"4C9A2C",2,1,1}, {2,0.038,0.038,0.038,-0.198,0.183,-1.172,0,0,0,"D8F0FF",2,1,0}, {1,0.1,0.25,0.25,-0.485,0.15,-0.788,0,1.871,0,"34373A",0,1,0},
                    {1,0.18,0.28,0.28,-0.526,0.15,-0.922,0,1.871,0,"222427",1,1,0}, {1,0.05,0.3,0.3,-0.56,0.15,-1.031,0,1.871,0,"45494D",1,1,0}, {0,0.035,0.025,0.153,-0.392,0.15,-0.963,0,0.3,-1.571,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,-0.418,0.232,-0.955,0,0.3,-0.942,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.485,0.283,-0.934,0,0.3,-0.314,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.567,0.283,-0.909,0,0.3,0.314,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,-0.634,0.232,-0.888,0,0.3,0.942,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.66,0.15,-0.88,0,0.3,1.571,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.634,0.068,-0.888,0,0.3,2.199,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,-0.567,0.017,-0.909,0,0.3,2.827,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.485,0.017,-0.934,0,0.3,-2.827,"45494D",0,1,0}, {0,0.035,0.025,0.153,-0.418,0.068,-0.955,0,0.3,-2.199,"45494D",0,1,0},
                    {1,0.012,0.266,0.266,-0.569,0.15,-1.059,0,1.871,0,"08080A",0,1,0}, {1,0.012,0.216,0.216,-0.572,0.15,-1.069,0,1.871,0,"4C9A2C",2,1,1}, {2,0.035,0.035,0.035,-0.61,0.189,-1.067,0,0,0,"D8F0FF",2,1,0},
                    {0,0.035,0.035,0.012,-0.42,0.37,-0.875,0,0,0,"0C0D0E",0,1,0}, {0,0.56,0.27,0.24,0.284,0.19,-0.71,0,-0.09,0,"34373A",0,1,0}, {0,0.6,0.11,0.29,0.29,0.37,-0.72,0,-0.09,0,"222427",0,1,0},
                    {1,0.1,0.27,0.27,0.155,0.14,-0.85,0,1.571,0,"34373A",0,1,0}, {1,0.2,0.3,0.3,0.155,0.14,-1,0,1.571,0,"222427",1,1,0}, {1,0.06,0.33,0.33,0.155,0.14,-1.13,0,1.571,0,"45494D",1,1,0},
                    {0,0.035,0.025,0.17,0.305,0.14,-1,0,0,-1.571,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.285,0.215,-1,0,0,-1.047,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.23,0.27,-1,0,0,-0.524,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,0.155,0.29,-1,0,0,0,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.08,0.27,-1,0,0,0.524,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.025,0.215,-1,0,0,1.047,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,0.005,0.14,-1,0,0,1.571,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.025,0.065,-1,0,0,2.094,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.08,0.01,-1,0,0,2.618,"45494D",0,1,0},
                    {0,0.035,0.025,0.17,0.155,-0.01,-1,0,0,3.142,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.23,0.01,-1,0,0,-2.618,"45494D",0,1,0}, {0,0.035,0.025,0.17,0.285,0.065,-1,0,0,-2.094,"45494D",0,1,0},
                    {1,0.012,0.288,0.288,0.155,0.14,-1.164,0,1.571,0,"08080A",0,1,0}, {1,0.012,0.238,0.238,0.155,0.14,-1.174,0,1.571,0,"4C9A2C",2,1,1}, {2,0.038,0.038,0.038,0.112,0.183,-1.172,0,0,0,"D8F0FF",2,1,0},
                    {1,0.1,0.25,0.25,0.485,0.15,-0.788,0,1.271,0,"34373A",0,1,0}, {1,0.18,0.28,0.28,0.526,0.15,-0.922,0,1.271,0,"222427",1,1,0}, {1,0.05,0.3,0.3,0.56,0.15,-1.031,0,1.271,0,"45494D",1,1,0},
                    {0,0.035,0.025,0.153,0.66,0.15,-0.88,0,-0.3,-1.571,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.634,0.232,-0.888,0,-0.3,-0.942,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.567,0.283,-0.909,0,-0.3,-0.314,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,0.485,0.283,-0.934,0,-0.3,0.314,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.418,0.232,-0.955,0,-0.3,0.942,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.392,0.15,-0.963,0,-0.3,1.571,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,0.418,0.068,-0.955,0,-0.3,2.199,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.485,0.017,-0.934,0,-0.3,2.827,"45494D",0,1,0}, {0,0.035,0.025,0.153,0.567,0.017,-0.909,0,-0.3,-2.827,"45494D",0,1,0},
                    {0,0.035,0.025,0.153,0.634,0.068,-0.888,0,-0.3,-2.199,"45494D",0,1,0}, {1,0.012,0.266,0.266,0.569,0.15,-1.059,0,1.271,0,"08080A",0,1,0}, {1,0.012,0.216,0.216,0.572,0.15,-1.069,0,1.271,0,"4C9A2C",2,1,1},
                    {2,0.035,0.035,0.035,0.532,0.189,-1.067,0,0,0,"D8F0FF",2,1,0}, {0,0.035,0.035,0.012,0.42,0.37,-0.875,0,0,0,"0C0D0E",0,1,0}, {0,0.34,0.12,0.2,0,0.47,-0.66,0,0,0,"222427",0,1,0},
                    {0,0.22,0.07,0.16,0,0.55,-0.63,0,0,0,"34373A",0,1,0}, {0,0.28,0.05,0.06,0,0.43,-0.86,0,0,0,"45494D",0,1,0}, {0,0.301,0.13,0.045,0.518,0.22,0.408,0,0.903,0,"4A3730",3,0,0},
                    {0,0.301,0.13,0.045,0.638,0.22,0.17,0,1.31,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,0.653,0.22,-0.096,0,1.717,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,0.561,0.22,-0.347,0,2.124,0,"4A3730",3,0,0},
                    {0,0.301,0.13,0.045,0.378,0.22,-0.541,0,2.531,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,0.133,0.22,-0.646,0,2.938,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,-0.133,0.22,-0.646,0,3.345,0,"4A3730",3,0,0},
                    {0,0.301,0.13,0.045,-0.378,0.22,-0.541,0,3.752,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,-0.561,0.22,-0.347,0,4.159,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,-0.653,0.22,-0.096,0,4.566,0,"4A3730",3,0,0},
                    {0,0.301,0.13,0.045,-0.638,0.22,0.17,0,4.973,0,"4A3730",3,0,0}, {0,0.301,0.13,0.045,-0.518,0.22,0.408,0,5.38,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.517,-0.449,-0.734,0,0,"4A3730",3,0,0},
                    {0,0.15,0.045,0.174,0,0.607,-0.323,-0.502,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.666,-0.179,-0.27,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.689,-0.026,-0.039,0,0,"4A3730",3,0,0},
                    {0,0.15,0.045,0.174,0,0.678,0.129,0.193,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.63,0.276,0.425,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.551,0.409,0.657,0,0,"4A3730",3,0,0},
                    {0,0.15,0.045,0.174,0,0.442,0.52,0.889,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.312,0.603,1.12,0,0,"4A3730",3,0,0}, {0,0.15,0.045,0.174,0,0.165,0.654,1.352,0,0,"4A3730",3,0,0},
                    {0,0.15,0.045,0.174,0,0.011,0.67,1.584,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.551,-0.392,-0.636,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.596,-0.322,-0.509,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,-0.24,0.632,-0.246,-0.382,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.659,-0.166,-0.255,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.675,-0.084,-0.127,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,-0.24,0.68,0,0,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.675,0.084,0.127,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.659,0.166,0.255,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,-0.24,0.632,0.246,0.382,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.596,0.322,0.509,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,-0.24,0.551,0.392,0.636,0,0,"4A3730",3,0,0},
                    {0,0.05,0.09,0.42,-0.62,0.29,-0.42,0,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.551,-0.392,-0.636,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.596,-0.322,-0.509,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,0.24,0.632,-0.246,-0.382,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.659,-0.166,-0.255,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.675,-0.084,-0.127,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,0.24,0.68,0,0,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.675,0.084,0.127,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.659,0.166,0.255,0,0,"4A3730",3,0,0},
                    {0,0.09,0.045,0.094,0.24,0.632,0.246,0.382,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.596,0.322,0.509,0,0,"4A3730",3,0,0}, {0,0.09,0.045,0.094,0.24,0.551,0.392,0.636,0,0,"4A3730",3,0,0},
                    {0,0.05,0.09,0.42,0.62,0.29,-0.42,0,0,0,"4A3730",3,0,0}, {0,0.06,0.05,0.34,-0.17,0.695,0.05,0,0,0,"4A3730",0,0,0}, {0,0.06,0.05,0.34,0.17,0.695,0.05,0,0,0,"4A3730",0,0,0},
                    {0,0.4,0.05,0.06,0,0.695,-0.12,0,0,0,"4A3730",0,0,0}, {0,0.4,0.05,0.06,0,0.695,0.22,0,0,0,"4A3730",0,0,0}, {1,0.008,0.157,0.157,-0.155,0.14,-1.182,0,1.571,0,"295418",2,1,1},
                    {1,0.008,0.081,0.081,-0.155,0.14,-1.186,0,1.571,0,"66CF3B",2,1,1}, {2,0.019,0.019,0.019,-0.119,0.1,-1.19,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.323,0.323,-0.155,0.14,-1.089,0,1.571,0,"2E3136",1,1,0},
                    {1,0.018,0.333,0.333,-0.155,0.14,-0.984,0,1.571,0,"2E3136",1,1,0}, {1,0.008,0.143,0.143,-0.574,0.15,-1.076,0,1.871,0,"295418",2,1,1}, {1,0.008,0.073,0.073,-0.575,0.15,-1.08,0,1.871,0,"66CF3B",2,1,1},
                    {2,0.017,0.017,0.017,-0.544,0.113,-1.084,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.301,0.301,-0.547,0.15,-0.987,0,1.871,0,"2E3136",1,1,0}, {1,0.018,0.311,0.311,-0.516,0.15,-0.887,0,1.871,0,"2E3136",1,1,0},
                    {1,0.008,0.157,0.157,0.155,0.14,-1.182,0,1.571,0,"295418",2,1,1}, {1,0.008,0.081,0.081,0.155,0.14,-1.186,0,1.571,0,"66CF3B",2,1,1}, {2,0.019,0.019,0.019,0.191,0.1,-1.19,0,0,0,"FFFFFF",2,1,0},
                    {1,0.018,0.323,0.323,0.155,0.14,-1.089,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.333,0.333,0.155,0.14,-0.984,0,1.571,0,"2E3136",1,1,0}, {1,0.008,0.143,0.143,0.574,0.15,-1.076,0,1.271,0,"295418",2,1,1},
                    {1,0.008,0.073,0.073,0.575,0.15,-1.08,0,1.271,0,"66CF3B",2,1,1}, {2,0.017,0.017,0.017,0.609,0.113,-1.084,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.301,0.301,0.547,0.15,-0.987,0,1.271,0,"2E3136",1,1,0},
                    {1,0.018,0.311,0.311,0.516,0.15,-0.887,0,1.271,0,"2E3136",1,1,0}, {0,0.26,0.13,0.07,-0.3,0.33,-0.62,0,0,0,"232327",3,1,0}, {0,0.26,0.13,0.07,0.3,0.33,-0.62,0,0,0,"232327",3,1,0},
                    {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"332621",3,0,0},
                    {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"332621",3,0,0},
                    {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0}, {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0}, {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"76584C",3,0,0},
                    {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"76584C",3,0,0}, {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"76584C",3,0,0}, {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"76584C",3,0,0},
                    {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"76584C",3,0,0}, {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"76584C",3,0,0}, {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"76584C",3,0,0},
                    {1,0.016,0.04,0.04,-0.53,0.37,-0.86,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.53,0.37,-0.87,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.1,0.37,-0.872,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,-0.1,0.37,-0.882,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.1,0.37,-0.872,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.1,0.37,-0.882,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,0.53,0.37,-0.86,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.53,0.37,-0.87,0,0,0.7,"1A1A1C",0,1,0}, {0,0.09,0.012,0.014,-0.174,0.33,-0.875,0,0,0,"0C0D0E",0,1,0},
                    {0,0.09,0.012,0.014,-0.174,0.358,-0.875,0,0,0,"0C0D0E",0,1,0}, {0,0.09,0.012,0.014,-0.174,0.386,-0.875,0,0,0,"0C0D0E",0,1,0}, {0,0.09,0.012,0.014,0.174,0.33,-0.875,0,0,0,"0C0D0E",0,1,0},
                    {0,0.09,0.012,0.014,0.174,0.358,-0.875,0,0,0,"0C0D0E",0,1,0}, {0,0.09,0.012,0.014,0.174,0.386,-0.875,0,0,0,"0C0D0E",0,1,0}, {1,0.07,0.09,0.09,0,0.615,-0.63,0,0,1.571,"5B6068",1,1,0},
                    {1,0.012,0.05,0.05,0,0.655,-0.63,0,0,1.571,"222427",1,1,0}, {1,0.08,0.12,0.12,-0.64,0.33,-0.7,0,0,0,"45494D",1,1,0}, {1,0.008,0.135,0.135,-0.615,0.33,-0.7,0,0,0,"6A6F74",1,1,0},
                    {1,0.008,0.135,0.135,-0.64,0.33,-0.7,0,0,0,"6A6F74",1,1,0}, {1,0.008,0.135,0.135,-0.665,0.33,-0.7,0,0,0,"6A6F74",1,1,0}, {0,0.022,0.04,0.07,-0.13,0.43,-0.66,0,0,0,"5B6068",0,1,0},
                    {0,0.022,0.04,0.07,-0.13,0.463,-0.66,0,0,0,"5B6068",0,1,0}, {0,0.022,0.04,0.07,-0.13,0.496,-0.66,0,0,0,"5B6068",0,1,0}, {0,0.022,0.04,0.07,-0.13,0.529,-0.66,0,0,0,"5B6068",0,1,0},
                    {1,0.08,0.12,0.12,0.64,0.33,-0.7,0,0,0,"45494D",1,1,0}, {1,0.008,0.135,0.135,0.615,0.33,-0.7,0,0,0,"6A6F74",1,1,0}, {1,0.008,0.135,0.135,0.64,0.33,-0.7,0,0,0,"6A6F74",1,1,0},
                    {1,0.008,0.135,0.135,0.665,0.33,-0.7,0,0,0,"6A6F74",1,1,0}, {0,0.022,0.04,0.07,0.13,0.43,-0.66,0,0,0,"5B6068",0,1,0}, {0,0.022,0.04,0.07,0.13,0.463,-0.66,0,0,0,"5B6068",0,1,0},
                    {0,0.022,0.04,0.07,0.13,0.496,-0.66,0,0,0,"5B6068",0,1,0}, {0,0.022,0.04,0.07,0.13,0.529,-0.66,0,0,0,"5B6068",0,1,0}, {0,0.035,0.035,0.012,0,0.47,-0.766,0,0,0,"FF3B30",2,1,0},
                    {0,0.12,0.04,0.012,0,0.19,-0.84,0,0,0,"8A8F96",1,1,0},
                }},
                {"ongto", "Hai Ống Lớn", "1C4FB8", {
                    {1,0.26,0.52,0.52,-0.3,0.13,-0.73,0,1.571,0,"17181B",0,1,0}, {1,0.07,0.4,0.4,-0.3,0.13,-0.895,0,1.571,0,"222429",1,1,0}, {1,0.1,0.47,0.47,-0.3,0.13,-0.98,0,1.571,0,"17181B",0,1,0},
                    {1,0.12,0.42,0.42,-0.3,0.13,-1.09,0,1.571,0,"222429",1,1,0}, {1,0.05,0.45,0.45,-0.3,0.13,-1.175,0,1.571,0,"33363C",1,1,0}, {0,0.045,0.025,0.102,-0.09,0.13,-1.09,0,0,-1.571,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,-0.111,0.221,-1.09,0,0,-1.122,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.169,0.294,-1.09,0,0,-0.673,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.253,0.335,-1.09,0,0,-0.224,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,-0.347,0.335,-1.09,0,0,0.224,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.431,0.294,-1.09,0,0,0.673,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.489,0.221,-1.09,0,0,1.122,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,-0.51,0.13,-1.09,0,0,1.571,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.489,0.039,-1.09,0,0,2.02,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.431,-0.034,-1.09,0,0,2.468,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,-0.347,-0.075,-1.09,0,0,2.917,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.253,-0.075,-1.09,0,0,-2.917,"33363C",0,1,0}, {0,0.045,0.025,0.102,-0.169,-0.034,-1.09,0,0,-2.468,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,-0.111,0.039,-1.09,0,0,-2.02,"33363C",0,1,0}, {1,0.012,0.35,0.35,-0.3,0.13,-1.204,0,1.571,0,"08080A",0,1,0}, {1,0.012,0.3,0.3,-0.3,0.13,-1.214,0,1.571,0,"1C4FB8",2,1,1},
                    {2,0.048,0.048,0.048,-0.354,0.184,-1.212,0,0,0,"D8F0FF",2,1,0}, {1,0.07,0.13,0.13,-0.57,0.13,-0.74,0,0,0,"222429",1,1,0}, {0,0.14,0.16,0.16,-0.2,0.38,-0.76,0,0,0,"17181B",0,1,0},
                    {1,0.09,0.15,0.15,-0.63,0.5,-0.76,0,0,0,"33363C",1,1,0}, {1,0.03,0.1,0.1,-0.68,0.5,-0.76,0,0,0,"222429",1,1,0}, {0,0.012,0.045,0.006,-0.22,0.505,-0.853,0,0,0,"E8E8E8",0,1,0},
                    {0,0.012,0.028,0.006,-0.26,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.012,0.045,0.006,-0.3,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.012,0.028,0.006,-0.34,0.505,-0.853,0,0,0,"E8E8E8",0,1,0},
                    {0,0.012,0.045,0.006,-0.38,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.02,0.02,0.006,-0.3,0.46,-0.853,0,0,0,"E8E8E8",0,1,0}, {1,0.26,0.52,0.52,0.3,0.13,-0.73,0,1.571,0,"17181B",0,1,0},
                    {1,0.07,0.4,0.4,0.3,0.13,-0.895,0,1.571,0,"222429",1,1,0}, {1,0.1,0.47,0.47,0.3,0.13,-0.98,0,1.571,0,"17181B",0,1,0}, {1,0.12,0.42,0.42,0.3,0.13,-1.09,0,1.571,0,"222429",1,1,0},
                    {1,0.05,0.45,0.45,0.3,0.13,-1.175,0,1.571,0,"33363C",1,1,0}, {0,0.045,0.025,0.102,0.51,0.13,-1.09,0,0,-1.571,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.489,0.221,-1.09,0,0,-1.122,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,0.431,0.294,-1.09,0,0,-0.673,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.347,0.335,-1.09,0,0,-0.224,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.253,0.335,-1.09,0,0,0.224,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,0.169,0.294,-1.09,0,0,0.673,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.111,0.221,-1.09,0,0,1.122,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.09,0.13,-1.09,0,0,1.571,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,0.111,0.039,-1.09,0,0,2.02,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.169,-0.034,-1.09,0,0,2.468,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.253,-0.075,-1.09,0,0,2.917,"33363C",0,1,0},
                    {0,0.045,0.025,0.102,0.347,-0.075,-1.09,0,0,-2.917,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.431,-0.034,-1.09,0,0,-2.468,"33363C",0,1,0}, {0,0.045,0.025,0.102,0.489,0.039,-1.09,0,0,-2.02,"33363C",0,1,0},
                    {1,0.012,0.35,0.35,0.3,0.13,-1.204,0,1.571,0,"08080A",0,1,0}, {1,0.012,0.3,0.3,0.3,0.13,-1.214,0,1.571,0,"1C4FB8",2,1,1}, {2,0.048,0.048,0.048,0.246,0.184,-1.212,0,0,0,"D8F0FF",2,1,0},
                    {1,0.07,0.13,0.13,0.57,0.13,-0.74,0,0,0,"222429",1,1,0}, {0,0.14,0.16,0.16,0.2,0.38,-0.76,0,0,0,"17181B",0,1,0}, {1,0.09,0.15,0.15,0.63,0.5,-0.76,0,0,0,"33363C",1,1,0},
                    {1,0.03,0.1,0.1,0.68,0.5,-0.76,0,0,0,"222429",1,1,0}, {0,0.012,0.045,0.006,0.22,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.012,0.028,0.006,0.26,0.505,-0.853,0,0,0,"E8E8E8",0,1,0},
                    {0,0.012,0.045,0.006,0.3,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.012,0.028,0.006,0.34,0.505,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,0.012,0.045,0.006,0.38,0.505,-0.853,0,0,0,"E8E8E8",0,1,0},
                    {0,0.02,0.02,0.006,0.3,0.46,-0.853,0,0,0,"E8E8E8",0,1,0}, {0,1.18,0.12,0.18,0,0.5,-0.76,0,0,0,"222429",0,1,0}, {0,0.3,0.1,0.14,0,0.36,-0.7,0,0,0,"17181B",0,1,0},
                    {0,0.34,0.07,0.2,0,0.595,-0.74,0,0,0,"17181B",0,1,0}, {0,0.2,0.24,0.14,-0.02,0.74,-0.72,0,0,0,"222429",0,1,0}, {0,0.24,0.06,0.17,-0.02,0.88,-0.72,0,0,0,"17181B",0,1,0},
                    {1,0.09,0.15,0.15,-0.15,0.74,-0.75,0,0,0,"33363C",1,1,0}, {1,0.02,0.06,0.06,-0.2,0.74,-0.75,0,0,0,"C9A84A",1,1,0}, {0,0.03,0.025,0.2,-0.12,0.64,-0.74,0,0,0,"33363C",0,1,0},
                    {0,0.03,0.025,0.2,-0.06,0.64,-0.74,0,0,0,"33363C",0,1,0}, {0,0.03,0.025,0.2,0,0.64,-0.74,0,0,0,"33363C",0,1,0}, {0,0.03,0.025,0.2,0.06,0.64,-0.74,0,0,0,"33363C",0,1,0},
                    {0,0.03,0.025,0.2,0.12,0.64,-0.74,0,0,0,"33363C",0,1,0}, {0,0.295,0.15,0.045,0.537,0.2,0.384,0,0.949,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,0.644,0.2,0.146,0,1.348,0,"1B1C20",3,0,0},
                    {0,0.295,0.15,0.045,0.65,0.2,-0.115,0,1.746,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,0.554,0.2,-0.359,0,2.145,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,0.372,0.2,-0.546,0,2.544,0,"1B1C20",3,0,0},
                    {0,0.295,0.15,0.045,0.131,0.2,-0.647,0,2.942,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,-0.131,0.2,-0.647,0,3.341,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,-0.372,0.2,-0.546,0,3.739,0,"1B1C20",3,0,0},
                    {0,0.295,0.15,0.045,-0.554,0.2,-0.359,0,4.138,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,-0.65,0.2,-0.115,0,4.537,0,"1B1C20",3,0,0}, {0,0.295,0.15,0.045,-0.644,0.2,0.146,0,4.935,0,"1B1C20",3,0,0},
                    {0,0.295,0.15,0.045,-0.537,0.2,0.384,0,5.334,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.559,-0.398,-0.636,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.635,-0.267,-0.409,0,0,"1B1C20",3,0,0},
                    {0,0.15,0.045,0.171,0,0.679,-0.121,-0.182,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.689,0.03,0.045,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.665,0.18,0.273,0,0,"1B1C20",3,0,0},
                    {0,0.15,0.045,0.171,0,0.608,0.321,0.5,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.52,0.445,0.727,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.407,0.547,0.955,0,0,"1B1C20",3,0,0},
                    {0,0.15,0.045,0.171,0,0.274,0.62,1.182,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,0.128,0.661,1.409,0,0,"1B1C20",3,0,0}, {0,0.15,0.045,0.171,0,-0.024,0.669,1.636,0,0,"1B1C20",3,0,0},
                    {1,0.008,0.198,0.198,-0.3,0.13,-1.222,0,1.571,0,"0F2B65",2,1,1}, {1,0.008,0.102,0.102,-0.3,0.13,-1.226,0,1.571,0,"256AF8",2,1,1}, {2,0.024,0.024,0.024,-0.255,0.079,-1.23,0,0,0,"FFFFFF",2,1,0},
                    {1,0.018,0.385,0.385,-0.3,0.13,-1.129,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.395,0.395,-0.3,0.13,-1.024,0,1.571,0,"2E3136",1,1,0}, {1,0.008,0.198,0.198,0.3,0.13,-1.222,0,1.571,0,"0F2B65",2,1,1},
                    {1,0.008,0.102,0.102,0.3,0.13,-1.226,0,1.571,0,"256AF8",2,1,1}, {2,0.024,0.024,0.024,0.345,0.079,-1.23,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.385,0.385,0.3,0.13,-1.129,0,1.571,0,"2E3136",1,1,0},
                    {1,0.018,0.395,0.395,0.3,0.13,-1.024,0,1.571,0,"2E3136",1,1,0}, {0,0.26,0.13,0.07,-0.3,0.33,-0.62,0,0,0,"232327",3,1,0}, {0,0.26,0.13,0.07,0.3,0.33,-0.62,0,0,0,"232327",3,1,0},
                    {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"121316",3,0,0},
                    {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"121316",3,0,0},
                    {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0}, {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0}, {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"2B2C33",3,0,0},
                    {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"2B2C33",3,0,0}, {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"2B2C33",3,0,0}, {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"2B2C33",3,0,0},
                    {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"2B2C33",3,0,0}, {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"2B2C33",3,0,0}, {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"2B2C33",3,0,0},
                    {1,0.016,0.04,0.04,-0.55,0.5,-0.857,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.55,0.5,-0.867,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.45,0.5,-0.857,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,-0.45,0.5,-0.867,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.45,0.5,-0.857,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.45,0.5,-0.867,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,0.55,0.5,-0.857,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.55,0.5,-0.867,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.09,0.595,-0.845,0,1.571,0,"6A6F74",1,1,0},
                    {0,0.028,0.006,0.004,-0.09,0.595,-0.855,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.09,0.595,-0.845,0,1.571,0,"6A6F74",1,1,0}, {0,0.028,0.006,0.004,0.09,0.595,-0.855,0,0,0.7,"1A1A1C",0,1,0},
                    {0,0.035,0.012,0.012,-0.71,0.5,-0.708,0,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.531,-0.718,-0.628,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.549,-0.744,-1.257,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,-0.71,0.549,-0.776,-1.885,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.531,-0.802,-2.513,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.5,-0.812,-3.142,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,-0.71,0.469,-0.802,-3.77,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.451,-0.776,-4.398,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,-0.71,0.451,-0.744,-5.027,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,-0.71,0.469,-0.718,-5.655,0,0,"55595F",0,1,0}, {0,0.02,0.06,0.02,-0.45,0.57,-0.76,0,0,0,"33363C",0,1,0}, {0,0.02,0.06,0.02,-0.485,0.57,-0.76,0,0,0,"33363C",0,1,0},
                    {0,0.02,0.06,0.02,-0.52,0.57,-0.76,0,0,0,"33363C",0,1,0}, {0,0.02,0.06,0.02,-0.555,0.57,-0.76,0,0,0,"33363C",0,1,0}, {1,0.3,0.035,0.035,-0.56,0.44,-0.55,0,1.571,0,"0A0A0C",1,1,0},
                    {1,0.05,0.06,0.06,-0.56,0.44,-0.69,0,1.571,0,"C9A84A",1,1,0}, {0,0.035,0.012,0.012,0.71,0.5,-0.708,0,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.531,-0.718,-0.628,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,0.71,0.549,-0.744,-1.257,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.549,-0.776,-1.885,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.531,-0.802,-2.513,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,0.71,0.5,-0.812,-3.142,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.469,-0.802,-3.77,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.451,-0.776,-4.398,0,0,"55595F",0,1,0},
                    {0,0.035,0.012,0.012,0.71,0.451,-0.744,-5.027,0,0,"55595F",0,1,0}, {0,0.035,0.012,0.012,0.71,0.469,-0.718,-5.655,0,0,"55595F",0,1,0}, {0,0.02,0.06,0.02,0.45,0.57,-0.76,0,0,0,"33363C",0,1,0},
                    {0,0.02,0.06,0.02,0.485,0.57,-0.76,0,0,0,"33363C",0,1,0}, {0,0.02,0.06,0.02,0.52,0.57,-0.76,0,0,0,"33363C",0,1,0}, {0,0.02,0.06,0.02,0.555,0.57,-0.76,0,0,0,"33363C",0,1,0},
                    {1,0.3,0.035,0.035,0.56,0.44,-0.55,0,1.571,0,"0A0A0C",1,1,0}, {1,0.05,0.06,0.06,0.56,0.44,-0.69,0,1.571,0,"C9A84A",1,1,0}, {0,0.035,0.035,0.012,0.05,0.78,-0.795,0,0,0,"FF3B30",2,1,0},
                    {0,0.12,0.012,0.008,-0.02,0.69,-0.793,0,0,0,"45494D",0,1,0}, {0,0.12,0.012,0.008,-0.02,0.72,-0.793,0,0,0,"45494D",0,1,0}, {0,0.12,0.012,0.008,-0.02,0.75,-0.793,0,0,0,"45494D",0,1,0},
                }},
                {"matxanh", "Mắt Xanh", "2B35FF", {
                    {1,0.14,0.3,0.3,-0.37,0.1,-0.77,0,1.571,0,"17171D",1,1,0}, {1,0.07,0.26,0.26,-0.37,0.1,-0.875,0,1.571,0,"0D0D11",0,1,0}, {1,0.2,0.37,0.37,-0.37,0.1,-1.01,0,1.571,0,"17171D",1,1,0},
                    {1,0.05,0.35,0.35,-0.37,0.1,-1.135,0,1.571,0,"0D0D11",0,1,0}, {0,0.028,0.025,0.17,-0.185,0.1,-1.01,0,0,-1.571,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.196,0.163,-1.01,0,0,-1.222,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.228,0.219,-1.01,0,0,-0.873,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.277,0.26,-1.01,0,0,-0.524,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.338,0.282,-1.01,0,0,-0.175,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.402,0.282,-1.01,0,0,0.175,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.462,0.26,-1.01,0,0,0.524,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.512,0.219,-1.01,0,0,0.873,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.544,0.163,-1.01,0,0,1.222,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.555,0.1,-1.01,0,0,1.571,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.544,0.037,-1.01,0,0,1.92,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.512,-0.019,-1.01,0,0,2.269,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.463,-0.06,-1.01,0,0,2.618,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.402,-0.082,-1.01,0,0,2.967,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.338,-0.082,-1.01,0,0,-2.967,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.278,-0.06,-1.01,0,0,-2.618,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,-0.228,-0.019,-1.01,0,0,-2.269,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,-0.196,0.037,-1.01,0,0,-1.92,"2A2A33",0,1,0}, {1,0.012,0.3,0.3,-0.37,0.1,-1.164,0,1.571,0,"08080A",0,1,0}, {1,0.012,0.25,0.25,-0.37,0.1,-1.174,0,1.571,0,"2B35FF",2,1,1},
                    {2,0.04,0.04,0.04,-0.415,0.145,-1.172,0,0,0,"D8F0FF",2,1,0}, {0,0.22,0.14,0.2,-0.24,0.28,-0.72,0,0,0,"0D0D11",0,1,0}, {0,0.1,0.2,0.14,-0.19,0.16,-0.74,0,0,0,"17171D",0,1,0},
                    {1,0.08,0.13,0.13,-0.43,0.37,-0.72,0,0,0,"17171D",1,1,0}, {1,0.008,0.145,0.145,-0.405,0.37,-0.72,0,0,0,"2A2A33",1,1,0}, {1,0.008,0.145,0.145,-0.43,0.37,-0.72,0,0,0,"2A2A33",1,1,0},
                    {1,0.008,0.145,0.145,-0.455,0.37,-0.72,0,0,0,"2A2A33",1,1,0}, {1,0.14,0.3,0.3,0.37,0.1,-0.77,0,1.571,0,"17171D",1,1,0}, {1,0.07,0.26,0.26,0.37,0.1,-0.875,0,1.571,0,"0D0D11",0,1,0},
                    {1,0.2,0.37,0.37,0.37,0.1,-1.01,0,1.571,0,"17171D",1,1,0}, {1,0.05,0.35,0.35,0.37,0.1,-1.135,0,1.571,0,"0D0D11",0,1,0}, {0,0.028,0.025,0.17,0.555,0.1,-1.01,0,0,-1.571,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.544,0.163,-1.01,0,0,-1.222,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.512,0.219,-1.01,0,0,-0.873,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.463,0.26,-1.01,0,0,-0.524,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.402,0.282,-1.01,0,0,-0.175,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.338,0.282,-1.01,0,0,0.175,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.278,0.26,-1.01,0,0,0.524,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.228,0.219,-1.01,0,0,0.873,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.196,0.163,-1.01,0,0,1.222,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.185,0.1,-1.01,0,0,1.571,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.196,0.037,-1.01,0,0,1.92,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.228,-0.019,-1.01,0,0,2.269,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.277,-0.06,-1.01,0,0,2.618,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.338,-0.082,-1.01,0,0,2.967,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.402,-0.082,-1.01,0,0,-2.967,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.462,-0.06,-1.01,0,0,-2.618,"2A2A33",0,1,0},
                    {0,0.028,0.025,0.17,0.512,-0.019,-1.01,0,0,-2.269,"2A2A33",0,1,0}, {0,0.028,0.025,0.17,0.544,0.037,-1.01,0,0,-1.92,"2A2A33",0,1,0}, {1,0.012,0.3,0.3,0.37,0.1,-1.164,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.25,0.25,0.37,0.1,-1.174,0,1.571,0,"2B35FF",2,1,1}, {2,0.04,0.04,0.04,0.325,0.145,-1.172,0,0,0,"D8F0FF",2,1,0}, {0,0.22,0.14,0.2,0.24,0.28,-0.72,0,0,0,"0D0D11",0,1,0},
                    {0,0.1,0.2,0.14,0.19,0.16,-0.74,0,0,0,"17171D",0,1,0}, {1,0.08,0.13,0.13,0.43,0.37,-0.72,0,0,0,"17171D",1,1,0}, {1,0.008,0.145,0.145,0.405,0.37,-0.72,0,0,0,"2A2A33",1,1,0},
                    {1,0.008,0.145,0.145,0.43,0.37,-0.72,0,0,0,"2A2A33",1,1,0}, {1,0.008,0.145,0.145,0.455,0.37,-0.72,0,0,0,"2A2A33",1,1,0}, {0,0.46,0.24,0.24,0,0.33,-0.7,0,0,0,"17171D",0,1,0},
                    {0,0.3,0.14,0.2,0,0.51,-0.68,0,0,0,"0D0D11",0,1,0}, {0,0.22,0.1,0.24,0.03,0.62,-0.66,0,0,0,"17171D",0,1,0}, {0,0.14,0.09,0.12,-0.06,0.71,-0.66,0,0,0,"0D0D11",0,1,0},
                    {0,0.08,0.06,0.1,0.1,0.7,-0.62,0,0,0,"0D0D11",0,1,0}, {0,0.34,0.018,0.02,0,0.46,-0.79,0,0,0,"2A2A33",0,1,0}, {0,0.34,0.018,0.02,0,0.495,-0.79,0,0,0,"2A2A33",0,1,0},
                    {0,0.34,0.018,0.02,0,0.53,-0.79,0,0,0,"2A2A33",0,1,0}, {0,0.34,0.018,0.02,0,0.565,-0.79,0,0,0,"2A2A33",0,1,0}, {1,0.1,0.11,0.11,-0.2,0.52,-0.7,0,0,0,"2A2A33",1,1,0},
                    {1,0.06,0.12,0.12,0,0.3,-0.84,0,1.571,0,"2A2A33",1,1,0}, {0,0.298,0.12,0.045,0.526,0.2,0.399,0,0.922,0,"111115",3,0,0}, {0,0.298,0.12,0.045,0.64,0.2,0.16,0,1.325,0,"111115",3,0,0},
                    {0,0.298,0.12,0.045,0.652,0.2,-0.104,0,1.729,0,"111115",3,0,0}, {0,0.298,0.12,0.045,0.559,0.2,-0.352,0,2.133,0,"111115",3,0,0}, {0,0.298,0.12,0.045,0.376,0.2,-0.543,0,2.536,0,"111115",3,0,0},
                    {0,0.298,0.12,0.045,0.132,0.2,-0.647,0,2.94,0,"111115",3,0,0}, {0,0.298,0.12,0.045,-0.132,0.2,-0.647,0,3.343,0,"111115",3,0,0}, {0,0.298,0.12,0.045,-0.376,0.2,-0.543,0,3.747,0,"111115",3,0,0},
                    {0,0.298,0.12,0.045,-0.559,0.2,-0.352,0,4.151,0,"111115",3,0,0}, {0,0.298,0.12,0.045,-0.652,0.2,-0.104,0,4.554,0,"111115",3,0,0}, {0,0.298,0.12,0.045,-0.64,0.2,0.16,0,4.958,0,"111115",3,0,0},
                    {0,0.298,0.12,0.045,-0.526,0.2,0.399,0,5.361,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.538,-0.425,-0.686,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.621,-0.297,-0.459,0,0,"111115",3,0,0},
                    {0,0.12,0.045,0.171,0,0.672,-0.154,-0.232,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.69,-0.003,-0.005,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.673,0.148,0.223,0,0,"111115",3,0,0},
                    {0,0.12,0.045,0.171,0,0.623,0.291,0.45,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.542,0.42,0.677,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.434,0.527,0.905,0,0,"111115",3,0,0},
                    {0,0.12,0.045,0.171,0,0.305,0.606,1.132,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.161,0.655,1.359,0,0,"111115",3,0,0}, {0,0.12,0.045,0.171,0,0.01,0.67,1.586,0,0,"111115",3,0,0},
                    {1,0.008,0.165,0.165,-0.37,0.1,-1.182,0,1.571,0,"171D8C",2,1,1}, {1,0.008,0.085,0.085,-0.37,0.1,-1.186,0,1.571,0,"3A47FF",2,1,1}, {2,0.02,0.02,0.02,-0.333,0.058,-1.19,0,0,0,"FFFFFF",2,1,0},
                    {1,0.018,0.335,0.335,-0.37,0.1,-1.089,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.345,0.345,-0.37,0.1,-0.984,0,1.571,0,"2E3136",1,1,0}, {1,0.008,0.165,0.165,0.37,0.1,-1.182,0,1.571,0,"171D8C",2,1,1},
                    {1,0.008,0.085,0.085,0.37,0.1,-1.186,0,1.571,0,"3A47FF",2,1,1}, {2,0.02,0.02,0.02,0.407,0.058,-1.19,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.335,0.335,0.37,0.1,-1.089,0,1.571,0,"2E3136",1,1,0},
                    {1,0.018,0.345,0.345,0.37,0.1,-0.984,0,1.571,0,"2E3136",1,1,0}, {0,0.26,0.13,0.07,-0.3,0.33,-0.62,0,0,0,"232327",3,1,0}, {0,0.26,0.13,0.07,0.3,0.33,-0.62,0,0,0,"232327",3,1,0},
                    {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"0B0B0E",3,0,0},
                    {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"0B0B0E",3,0,0},
                    {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0}, {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0}, {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"1B1B21",3,0,0},
                    {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"1B1B21",3,0,0}, {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"1B1B21",3,0,0}, {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"1B1B21",3,0,0},
                    {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"1B1B21",3,0,0}, {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"1B1B21",3,0,0}, {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"1B1B21",3,0,0},
                    {1,0.016,0.04,0.04,-0.18,0.24,-0.827,0,1.571,0,"5B606A",1,1,0}, {0,0.028,0.006,0.004,-0.18,0.24,-0.837,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.18,0.42,-0.827,0,1.571,0,"5B606A",1,1,0},
                    {0,0.028,0.006,0.004,-0.18,0.42,-0.837,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.18,0.24,-0.827,0,1.571,0,"5B606A",1,1,0}, {0,0.028,0.006,0.004,0.18,0.24,-0.837,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,0.18,0.42,-0.827,0,1.571,0,"5B606A",1,1,0}, {0,0.028,0.006,0.004,0.18,0.42,-0.837,0,0,0.7,"1A1A1C",0,1,0}, {1,0.28,0.03,0.03,-0.3,0.42,-0.6,0,1.571,0,"08080A",1,1,0},
                    {0,0.05,0.05,0.09,-0.3,0.42,-0.73,0,0,0,"33363C",0,1,0}, {0,0.1,0.035,0.16,-0.24,0.365,-0.72,0,0,0,"2A2A33",0,1,0}, {1,0.28,0.03,0.03,0.3,0.42,-0.6,0,1.571,0,"08080A",1,1,0},
                    {0,0.05,0.05,0.09,0.3,0.42,-0.73,0,0,0,"33363C",0,1,0}, {0,0.1,0.035,0.16,0.24,0.365,-0.72,0,0,0,"2A2A33",0,1,0}, {0,0.024,0.02,0.12,-0.04,0.765,-0.66,0,0,0,"3A3A45",0,1,0},
                    {0,0.024,0.02,0.12,0.01,0.765,-0.66,0,0,0,"3A3A45",0,1,0}, {0,0.024,0.02,0.12,0.06,0.765,-0.66,0,0,0,"3A3A45",0,1,0}, {1,0.08,0.07,0.07,0.17,0.55,-0.68,0,0,0,"33333D",1,1,0},
                    {0,0.03,0.03,0.012,0.06,0.56,-0.79,0,0,0,"35FF6A",2,1,0},
                }},
                {"baong", "Ba Ống", "8FB51E", {
                    {0,0.82,0.46,0.2,0,0.22,-0.69,0,0,0,"141518",0,1,0}, {0,0.62,0.12,0.23,0,0.5,-0.68,0,0,0,"1F2125",0,1,0}, {0,0.66,0.025,0.25,0,0.4,-0.68,0,0,0,"141518",0,1,0},
                    {0,0.66,0.025,0.25,0,0.475,-0.68,0,0,0,"141518",0,1,0}, {0,0.66,0.025,0.25,0,0.55,-0.68,0,0,0,"141518",0,1,0}, {1,0.14,0.27,0.27,0,0.41,-0.83,0,1.571,0,"141518",0,1,0},
                    {1,0.06,0.23,0.23,0,0.41,-0.93,0,1.571,0,"1F2125",1,1,0}, {1,0.19,0.33,0.33,0,0.41,-1.055,0,1.571,0,"1F2125",1,1,0}, {1,0.05,0.34,0.34,0,0.41,-1.175,0,1.571,0,"141518",0,1,0},
                    {0,0.06,0.025,0.162,0.165,0.41,-1.055,0,0,-1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.117,0.527,-1.055,0,0,-0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,0,0.575,-1.055,0,0,0,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,-0.117,0.527,-1.055,0,0,0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.165,0.41,-1.055,0,0,1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.117,0.293,-1.055,0,0,2.356,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,0,0.245,-1.055,0,0,3.142,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.117,0.293,-1.055,0,0,-2.356,"34373D",0,1,0}, {1,0.012,0.27,0.27,0,0.41,-1.204,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.22,0.22,0,0.41,-1.214,0,1.571,0,"8FB51E",2,1,1}, {2,0.035,0.035,0.035,-0.04,0.45,-1.212,0,0,0,"D8F0FF",2,1,0}, {1,0.14,0.27,0.27,-0.29,0.04,-0.83,0,1.571,0,"141518",0,1,0},
                    {1,0.06,0.23,0.23,-0.29,0.04,-0.93,0,1.571,0,"1F2125",1,1,0}, {1,0.19,0.33,0.33,-0.29,0.04,-1.055,0,1.571,0,"1F2125",1,1,0}, {1,0.05,0.34,0.34,-0.29,0.04,-1.175,0,1.571,0,"141518",0,1,0},
                    {0,0.06,0.025,0.162,-0.125,0.04,-1.055,0,0,-1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.173,0.157,-1.055,0,0,-0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.29,0.205,-1.055,0,0,0,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,-0.407,0.157,-1.055,0,0,0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.455,0.04,-1.055,0,0,1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.407,-0.077,-1.055,0,0,2.356,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,-0.29,-0.125,-1.055,0,0,3.142,"34373D",0,1,0}, {0,0.06,0.025,0.162,-0.173,-0.077,-1.055,0,0,-2.356,"34373D",0,1,0}, {1,0.012,0.27,0.27,-0.29,0.04,-1.204,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.22,0.22,-0.29,0.04,-1.214,0,1.571,0,"8FB51E",2,1,1}, {2,0.035,0.035,0.035,-0.33,0.08,-1.212,0,0,0,"D8F0FF",2,1,0}, {1,0.14,0.27,0.27,0.29,0.04,-0.83,0,1.571,0,"141518",0,1,0},
                    {1,0.06,0.23,0.23,0.29,0.04,-0.93,0,1.571,0,"1F2125",1,1,0}, {1,0.19,0.33,0.33,0.29,0.04,-1.055,0,1.571,0,"1F2125",1,1,0}, {1,0.05,0.34,0.34,0.29,0.04,-1.175,0,1.571,0,"141518",0,1,0},
                    {0,0.06,0.025,0.162,0.455,0.04,-1.055,0,0,-1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.407,0.157,-1.055,0,0,-0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.29,0.205,-1.055,0,0,0,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,0.173,0.157,-1.055,0,0,0.785,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.125,0.04,-1.055,0,0,1.571,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.173,-0.077,-1.055,0,0,2.356,"34373D",0,1,0},
                    {0,0.06,0.025,0.162,0.29,-0.125,-1.055,0,0,3.142,"34373D",0,1,0}, {0,0.06,0.025,0.162,0.407,-0.077,-1.055,0,0,-2.356,"34373D",0,1,0}, {1,0.012,0.27,0.27,0.29,0.04,-1.204,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.22,0.22,0.29,0.04,-1.214,0,1.571,0,"8FB51E",2,1,1}, {2,0.035,0.035,0.035,0.25,0.08,-1.212,0,0,0,"D8F0FF",2,1,0}, {0,0.2,0.36,0.24,-0.53,0.22,-0.62,0,0.35,0,"1F2125",0,1,0},
                    {0,0.05,0.22,0.06,-0.56,0.22,-0.755,0,0.35,0,"0A0A0C",0,1,0}, {1,0.05,0.045,0.045,-0.6,0.34,-0.74,0,1.571,0,"34373D",1,1,0}, {1,0.05,0.045,0.045,-0.6,0.1,-0.74,0,1.571,0,"34373D",1,1,0},
                    {0,0.2,0.36,0.24,0.53,0.22,-0.62,0,-0.35,0,"1F2125",0,1,0}, {0,0.05,0.22,0.06,0.56,0.22,-0.755,0,-0.35,0,"0A0A0C",0,1,0}, {1,0.05,0.045,0.045,0.6,0.34,-0.74,0,1.571,0,"34373D",1,1,0},
                    {1,0.05,0.045,0.045,0.6,0.1,-0.74,0,1.571,0,"34373D",1,1,0}, {0,0.14,0.12,0.1,0,0.13,-0.8,0,0,0,"1F2125",0,1,0}, {0,0.282,0.24,0.045,0.57,0.2,0.334,0,1.041,0,"1E5266",3,0,0},
                    {0,0.282,0.24,0.045,0.653,0.2,0.097,0,1.423,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,0.642,0.2,-0.153,0,1.805,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,0.539,0.2,-0.381,0,2.187,0,"1E5266",3,0,0},
                    {0,0.282,0.24,0.045,0.358,0.2,-0.555,0,2.569,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,0.125,0.2,-0.648,0,2.951,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,-0.125,0.2,-0.648,0,3.333,0,"1E5266",3,0,0},
                    {0,0.282,0.24,0.045,-0.358,0.2,-0.555,0,3.714,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,-0.539,0.2,-0.381,0,4.096,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,-0.642,0.2,-0.153,0,4.478,0,"1E5266",3,0,0},
                    {0,0.282,0.24,0.045,-0.653,0.2,0.097,0,4.86,0,"1E5266",3,0,0}, {0,0.282,0.24,0.045,-0.57,0.2,0.334,0,5.242,0,"1E5266",3,0,0}, {0,0.139,0.08,0.045,0.301,0.2,-0.621,0,2.69,0,"141518",3,0,0},
                    {0,0.139,0.08,0.045,0.185,0.2,-0.665,0,2.87,0,"141518",3,0,0}, {0,0.139,0.08,0.045,0.063,0.2,-0.687,0,3.05,0,"141518",3,0,0}, {0,0.139,0.08,0.045,-0.061,0.2,-0.687,0,3.23,0,"141518",3,0,0},
                    {0,0.139,0.08,0.045,-0.183,0.2,-0.665,0,3.41,0,"141518",3,0,0}, {0,0.139,0.08,0.045,-0.299,0.2,-0.622,0,3.59,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.575,-0.376,-0.595,0,0,"141518",3,0,0},
                    {0,0.1,0.045,0.157,0,0.641,-0.252,-0.386,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.679,-0.118,-0.177,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.69,0.021,0.032,0,0,"141518",3,0,0},
                    {0,0.1,0.045,0.157,0,0.671,0.16,0.241,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.623,0.291,0.45,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.55,0.41,0.659,0,0,"141518",3,0,0},
                    {0,0.1,0.045,0.157,0,0.453,0.511,0.868,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.337,0.59,1.077,0,0,"141518",3,0,0}, {0,0.1,0.045,0.157,0,0.208,0.643,1.286,0,0,"141518",3,0,0},
                    {0,0.1,0.045,0.157,0,0.07,0.668,1.495,0,0,"141518",3,0,0}, {1,0.008,0.145,0.145,0,0.41,-1.222,0,1.571,0,"4E6310",2,1,1}, {1,0.008,0.075,0.075,0,0.41,-1.226,0,1.571,0,"C1F428",2,1,1},
                    {2,0.018,0.018,0.018,0.033,0.373,-1.23,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.305,0.305,0,0.41,-1.129,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.315,0.315,0,0.41,-1.024,0,1.571,0,"2E3136",1,1,0},
                    {1,0.008,0.145,0.145,-0.29,0.04,-1.222,0,1.571,0,"4E6310",2,1,1}, {1,0.008,0.075,0.075,-0.29,0.04,-1.226,0,1.571,0,"C1F428",2,1,1}, {2,0.018,0.018,0.018,-0.257,0.003,-1.23,0,0,0,"FFFFFF",2,1,0},
                    {1,0.018,0.305,0.305,-0.29,0.04,-1.129,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.315,0.315,-0.29,0.04,-1.024,0,1.571,0,"2E3136",1,1,0}, {1,0.008,0.145,0.145,0.29,0.04,-1.222,0,1.571,0,"4E6310",2,1,1},
                    {1,0.008,0.075,0.075,0.29,0.04,-1.226,0,1.571,0,"C1F428",2,1,1}, {2,0.018,0.018,0.018,0.323,0.003,-1.23,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.305,0.305,0.29,0.04,-1.129,0,1.571,0,"2E3136",1,1,0},
                    {1,0.018,0.315,0.315,0.29,0.04,-1.024,0,1.571,0,"2E3136",1,1,0}, {0,0.26,0.13,0.07,-0.3,0.33,-0.62,0,0,0,"232327",3,1,0}, {0,0.26,0.13,0.07,0.3,0.33,-0.62,0,0,0,"232327",3,1,0},
                    {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"153947",3,0,0},
                    {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"153947",3,0,0},
                    {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0}, {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0}, {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"3083A3",3,0,0},
                    {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"3083A3",3,0,0}, {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"3083A3",3,0,0}, {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"3083A3",3,0,0},
                    {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"3083A3",3,0,0}, {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"3083A3",3,0,0}, {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"3083A3",3,0,0},
                    {1,0.016,0.04,0.04,-0.37,0.03,-0.795,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.37,0.03,-0.805,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.37,0.4,-0.795,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,-0.37,0.4,-0.805,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.37,0.03,-0.795,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.37,0.03,-0.805,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,0.37,0.4,-0.795,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.37,0.4,-0.805,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.14,0.2,-0.795,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,-0.14,0.2,-0.805,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.14,0.2,-0.795,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.14,0.2,-0.805,0,0,0.7,"1A1A1C",0,1,0},
                    {0,0.11,0.014,0.02,-0.49,0.29,-0.745,0,0.35,0,"0A0A0C",0,1,0}, {0,0.11,0.014,0.02,-0.49,0.245,-0.745,0,0.35,0,"0A0A0C",0,1,0}, {0,0.11,0.014,0.02,-0.49,0.2,-0.745,0,0.35,0,"0A0A0C",0,1,0},
                    {0,0.11,0.014,0.02,-0.49,0.155,-0.745,0,0.35,0,"0A0A0C",0,1,0}, {1,0.09,0.07,0.07,-0.53,0.43,-0.62,0,0,1.571,"4A4E55",1,1,0}, {1,0.02,0.085,0.085,-0.53,0.485,-0.62,0,0,1.571,"2A2D32",1,1,0},
                    {0,0.11,0.014,0.02,0.49,0.29,-0.745,0,-0.35,0,"0A0A0C",0,1,0}, {0,0.11,0.014,0.02,0.49,0.245,-0.745,0,-0.35,0,"0A0A0C",0,1,0}, {0,0.11,0.014,0.02,0.49,0.2,-0.745,0,-0.35,0,"0A0A0C",0,1,0},
                    {0,0.11,0.014,0.02,0.49,0.155,-0.745,0,-0.35,0,"0A0A0C",0,1,0}, {1,0.09,0.07,0.07,0.53,0.43,-0.62,0,0,1.571,"4A4E55",1,1,0}, {1,0.02,0.085,0.085,0.53,0.485,-0.62,0,0,1.571,"2A2D32",1,1,0},
                    {0,0.035,0.035,0.012,0,0.14,-0.856,0,0,0,"FF3B30",2,1,0}, {0,0.24,0.05,0.14,0,0.59,-0.68,0,0,0,"2A2D32",0,1,0}, {0,0.1,0.06,0.08,0,0.64,-0.66,0,0,0,"141518",0,1,0},
                }},
                {"hop", "Hộp Cổ Điển", "2E8A10", {
                    {0,1.16,0.44,0.3,0,0.17,-0.76,0,0,0,"1B1B1D",3,1,0}, {1,0.05,0.4,0.4,-0.31,0.15,-0.93,0,1.571,0,"2B2B2E",0,1,0}, {1,0.04,0.33,0.33,-0.31,0.15,-0.96,0,1.571,0,"0E0E10",0,1,0},
                    {2,0.27,0.27,0.27,-0.31,0.15,-0.9,0,0,0,"2E8A10",2,1,1}, {2,0.05,0.05,0.05,-0.36,0.21,-1.02,0,0,0,"E8FFD8",2,1,0}, {0,0.11,0.028,0.012,-0.105,0.37,-0.917,0,0,-0.75,"F2F2F2",0,1,0},
                    {0,0.11,0.028,0.012,-0.155,0.37,-0.917,0,0,0.75,"F2F2F2",0,1,0}, {0,0.05,0.2,0.16,-0.605,0.19,-0.66,0,0,0,"B9751C",0,1,0}, {1,0.05,0.4,0.4,0.31,0.15,-0.93,0,1.571,0,"2B2B2E",0,1,0},
                    {1,0.04,0.33,0.33,0.31,0.15,-0.96,0,1.571,0,"0E0E10",0,1,0}, {2,0.27,0.27,0.27,0.31,0.15,-0.9,0,0,0,"2E8A10",2,1,1}, {2,0.05,0.05,0.05,0.26,0.21,-1.02,0,0,0,"E8FFD8",2,1,0},
                    {0,0.11,0.028,0.012,0.105,0.37,-0.917,0,0,0.75,"F2F2F2",0,1,0}, {0,0.11,0.028,0.012,0.155,0.37,-0.917,0,0,-0.75,"F2F2F2",0,1,0}, {0,0.05,0.2,0.16,0.605,0.19,-0.66,0,0,0,"B9751C",0,1,0},
                    {0,0.13,0.1,0.34,0,0.43,-0.74,0,0,0,"B9751C",0,1,0}, {1,0.17,0.05,0.05,0,0.43,-0.92,0,0,0,"8F5812",1,1,0}, {0,0.268,0.17,0.045,0.619,0.19,0.256,0,1.178,0,"B9751C",3,0,0},
                    {0,0.268,0.17,0.045,0.67,0.19,0.024,0,1.535,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,0.636,0.19,-0.212,0,1.892,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,0.522,0.19,-0.42,0,2.249,0,"B9751C",3,0,0},
                    {0,0.268,0.17,0.045,0.342,0.19,-0.576,0,2.606,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,0.119,0.19,-0.659,0,2.963,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,-0.119,0.19,-0.659,0,3.32,0,"B9751C",3,0,0},
                    {0,0.268,0.17,0.045,-0.342,0.19,-0.576,0,3.677,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,-0.522,0.19,-0.42,0,4.034,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,-0.636,0.19,-0.212,0,4.391,0,"B9751C",3,0,0},
                    {0,0.268,0.17,0.045,-0.67,0.19,0.024,0,4.748,0,"B9751C",3,0,0}, {0,0.268,0.17,0.045,-0.619,0.19,0.256,0,5.105,0,"B9751C",3,0,0}, {0,0.05,0.17,0.3,-0.605,0.19,-0.45,0,0,0,"B9751C",3,0,0},
                    {0,0.05,0.17,0.3,0.605,0.19,-0.45,0,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.497,-0.471,-0.78,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.595,-0.344,-0.539,0,0,"B9751C",3,0,0},
                    {0,0.17,0.045,0.181,0,0.661,-0.197,-0.298,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.689,-0.038,-0.057,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.679,0.123,0.184,0,0,"B9751C",3,0,0},
                    {0,0.17,0.045,0.181,0,0.63,0.276,0.425,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.547,0.414,0.666,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.433,0.528,0.907,0,0,"B9751C",3,0,0},
                    {0,0.17,0.045,0.181,0,0.295,0.611,1.148,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,0.141,0.659,1.389,0,0,"B9751C",3,0,0}, {0,0.17,0.045,0.181,0,-0.019,0.669,1.63,0,0,"B9751C",3,0,0},
                    {0,0.03,0.045,0.188,0,0.516,-0.49,-0.78,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.618,-0.358,-0.539,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.686,-0.204,-0.298,0,0,"8F5812",3,0,0},
                    {0,0.03,0.045,0.188,0,0.716,-0.04,-0.057,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.705,0.128,0.184,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.655,0.287,0.425,0,0,"8F5812",3,0,0},
                    {0,0.03,0.045,0.188,0,0.568,0.431,0.666,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.45,0.549,0.907,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,0.306,0.636,1.148,0,0,"8F5812",3,0,0},
                    {0,0.03,0.045,0.188,0,0.146,0.685,1.389,0,0,"8F5812",3,0,0}, {0,0.03,0.045,0.188,0,-0.021,0.696,1.63,0,0,"8F5812",3,0,0}, {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0},
                    {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"121214",3,0,0}, {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0},
                    {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0}, {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"121214",3,0,0}, {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0},
                    {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0}, {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"2B2B2E",3,0,0}, {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"2B2B2E",3,0,0},
                    {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"2B2B2E",3,0,0}, {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"2B2B2E",3,0,0}, {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"2B2B2E",3,0,0},
                    {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"2B2B2E",3,0,0}, {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"2B2B2E",3,0,0}, {1,0.016,0.04,0.04,-0.53,0.01,-0.916,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,-0.53,0.01,-0.926,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,-0.53,0.33,-0.916,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.53,0.33,-0.926,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,0.53,0.01,-0.916,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.53,0.01,-0.926,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.53,0.33,-0.916,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,0.53,0.33,-0.926,0,0,0.7,"1A1A1C",0,1,0}, {1,0.012,0.028,0.028,-0.132,0.15,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.166,0.255,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,-0.255,0.319,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.365,0.319,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.454,0.255,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,-0.488,0.15,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.454,0.045,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.365,-0.019,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,-0.255,-0.019,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,-0.166,0.045,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.488,0.15,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,0.454,0.255,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.365,0.319,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.255,0.319,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,0.166,0.255,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.132,0.15,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.166,0.045,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {1,0.012,0.028,0.028,0.255,-0.019,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.365,-0.019,-0.962,0,1.571,0,"4A4A4F",1,1,0}, {1,0.012,0.028,0.028,0.454,0.045,-0.962,0,1.571,0,"4A4A4F",1,1,0},
                    {0,1.17,0.014,0.31,0,-0.055,-0.76,0,0,0,"3A3A3E",0,1,0}, {0,1.17,0.014,0.31,0,0.395,-0.76,0,0,0,"3A3A3E",0,1,0}, {0,0.02,0.11,0.01,-0.04,0.14,-0.916,0,0,0,"0A0A0C",0,1,0},
                    {0,0.02,0.11,0.01,0,0.14,-0.916,0,0,0,"0A0A0C",0,1,0}, {0,0.02,0.11,0.01,0.04,0.14,-0.916,0,0,0,"0A0A0C",0,1,0}, {0,0.05,0.035,0.012,0,0.26,-0.916,0,0,0,"FF3B30",2,1,0},
                    {1,0.012,0.045,0.045,0,0.485,-0.86,0,0,1.571,"D8D8D8",1,1,0}, {1,0.012,0.045,0.045,0,0.485,-0.66,0,0,1.571,"D8D8D8",1,1,0},
                }},
                {"botron", "Bo Tròn", "39FF32", {
                    {0,0.72,0.4,0.24,0,0.17,-0.74,0,0,0,"101113",0,1,0}, {1,0.24,0.4,0.4,-0.36,0.17,-0.74,0,1.571,0,"101113",0,1,0}, {0,0.2,0.3,0.14,-0.53,0.17,-0.66,0,0.5,0,"101113",0,1,0},
                    {1,0.08,0.33,0.33,-0.24,0.15,-0.88,0,1.571,0,"1C1E21",1,1,0}, {1,0.11,0.28,0.28,-0.24,0.15,-0.975,0,1.571,0,"101113",0,1,0}, {1,0.04,0.3,0.3,-0.24,0.15,-1.05,0,1.571,0,"33373B",1,1,0},
                    {0,0.03,0.025,0.093,-0.1,0.15,-0.975,0,0,-1.571,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.114,0.211,-0.975,0,0,-1.122,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.153,0.259,-0.975,0,0,-0.673,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,-0.209,0.286,-0.975,0,0,-0.224,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.271,0.286,-0.975,0,0,0.224,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.327,0.259,-0.975,0,0,0.673,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,-0.366,0.211,-0.975,0,0,1.122,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.38,0.15,-0.975,0,0,1.571,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.366,0.089,-0.975,0,0,2.02,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,-0.327,0.041,-0.975,0,0,2.468,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.271,0.014,-0.975,0,0,2.917,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.209,0.014,-0.975,0,0,-2.917,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,-0.153,0.041,-0.975,0,0,-2.468,"33373B",0,1,0}, {0,0.03,0.025,0.093,-0.114,0.089,-0.975,0,0,-2.02,"33373B",0,1,0}, {1,0.012,0.26,0.26,-0.24,0.15,-1.074,0,1.571,0,"08080A",0,1,0},
                    {1,0.012,0.21,0.21,-0.24,0.15,-1.084,0,1.571,0,"39FF32",2,1,1}, {2,0.034,0.034,0.034,-0.278,0.188,-1.082,0,0,0,"D8F0FF",2,1,0}, {0,0.05,0.14,0.12,-0.63,0.18,-0.55,0,0,0,"33373B",0,1,0},
                    {1,0.24,0.4,0.4,0.36,0.17,-0.74,0,1.571,0,"101113",0,1,0}, {0,0.2,0.3,0.14,0.53,0.17,-0.66,0,-0.5,0,"101113",0,1,0}, {1,0.08,0.33,0.33,0.24,0.15,-0.88,0,1.571,0,"1C1E21",1,1,0},
                    {1,0.11,0.28,0.28,0.24,0.15,-0.975,0,1.571,0,"101113",0,1,0}, {1,0.04,0.3,0.3,0.24,0.15,-1.05,0,1.571,0,"33373B",1,1,0}, {0,0.03,0.025,0.093,0.38,0.15,-0.975,0,0,-1.571,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,0.366,0.211,-0.975,0,0,-1.122,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.327,0.259,-0.975,0,0,-0.673,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.271,0.286,-0.975,0,0,-0.224,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,0.209,0.286,-0.975,0,0,0.224,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.153,0.259,-0.975,0,0,0.673,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.114,0.211,-0.975,0,0,1.122,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,0.1,0.15,-0.975,0,0,1.571,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.114,0.089,-0.975,0,0,2.02,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.153,0.041,-0.975,0,0,2.468,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,0.209,0.014,-0.975,0,0,2.917,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.271,0.014,-0.975,0,0,-2.917,"33373B",0,1,0}, {0,0.03,0.025,0.093,0.327,0.041,-0.975,0,0,-2.468,"33373B",0,1,0},
                    {0,0.03,0.025,0.093,0.366,0.089,-0.975,0,0,-2.02,"33373B",0,1,0}, {1,0.012,0.26,0.26,0.24,0.15,-1.074,0,1.571,0,"08080A",0,1,0}, {1,0.012,0.21,0.21,0.24,0.15,-1.084,0,1.571,0,"39FF32",2,1,1},
                    {2,0.034,0.034,0.034,0.202,0.188,-1.082,0,0,0,"D8F0FF",2,1,0}, {0,0.05,0.14,0.12,0.63,0.18,-0.55,0,0,0,"33373B",0,1,0}, {0,0.5,0.07,0.22,0,0.385,-0.73,0,0,0,"1C1E21",0,1,0},
                    {0,0.16,0.1,0.06,0,0.1,-0.87,0,0,0,"1C1E21",0,1,0}, {1,0.04,0.08,0.08,0.17,0.43,-0.74,0,0,1.571,"33373B",1,1,0}, {0,0.27,0.13,0.045,0.598,0.19,0.28,0,1.133,0,"141416",3,0,0},
                    {0,0.27,0.13,0.045,0.658,0.19,0.048,0,1.498,0,"141416",3,0,0}, {0,0.27,0.13,0.045,0.632,0.19,-0.19,0,1.863,0,"141416",3,0,0}, {0,0.27,0.13,0.045,0.522,0.19,-0.403,0,2.228,0,"141416",3,0,0},
                    {0,0.27,0.13,0.045,0.344,0.19,-0.563,0,2.594,0,"141416",3,0,0}, {0,0.27,0.13,0.045,0.12,0.19,-0.649,0,2.959,0,"141416",3,0,0}, {0,0.27,0.13,0.045,-0.12,0.19,-0.649,0,3.324,0,"141416",3,0,0},
                    {0,0.27,0.13,0.045,-0.344,0.19,-0.563,0,3.689,0,"141416",3,0,0}, {0,0.27,0.13,0.045,-0.522,0.19,-0.403,0,4.055,0,"141416",3,0,0}, {0,0.27,0.13,0.045,-0.632,0.19,-0.19,0,4.42,0,"141416",3,0,0},
                    {0,0.27,0.13,0.045,-0.658,0.19,0.048,0,4.785,0,"141416",3,0,0}, {0,0.27,0.13,0.045,-0.598,0.19,0.28,0,5.151,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.519,-0.447,-0.73,0,0,"141416",3,0,0},
                    {0,0.13,0.045,0.181,0,0.612,-0.315,-0.489,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.67,-0.164,-0.248,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.69,-0.005,-0.007,0,0,"141416",3,0,0},
                    {0,0.13,0.045,0.181,0,0.672,0.155,0.234,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.616,0.306,0.475,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.526,0.44,0.716,0,0,"141416",3,0,0},
                    {0,0.13,0.045,0.181,0,0.406,0.548,0.957,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.264,0.624,1.198,0,0,"141416",3,0,0}, {0,0.13,0.045,0.181,0,0.108,0.664,1.439,0,0,"141416",3,0,0},
                    {0,0.13,0.045,0.181,0,-0.053,0.666,1.68,0,0,"141416",3,0,0}, {1,0.008,0.139,0.139,-0.24,0.15,-1.092,0,1.571,0,"1F8C1B",2,1,1}, {1,0.008,0.071,0.071,-0.24,0.15,-1.096,0,1.571,0,"4CFF43",2,1,1},
                    {2,0.017,0.017,0.017,-0.208,0.114,-1.1,0,0,0,"FFFFFF",2,1,0}, {1,0.018,0.295,0.295,-0.24,0.15,-0.999,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.305,0.305,-0.24,0.15,-0.894,0,1.571,0,"2E3136",1,1,0},
                    {1,0.008,0.139,0.139,0.24,0.15,-1.092,0,1.571,0,"1F8C1B",2,1,1}, {1,0.008,0.071,0.071,0.24,0.15,-1.096,0,1.571,0,"4CFF43",2,1,1}, {2,0.017,0.017,0.017,0.271,0.114,-1.1,0,0,0,"FFFFFF",2,1,0},
                    {1,0.018,0.295,0.295,0.24,0.15,-0.999,0,1.571,0,"2E3136",1,1,0}, {1,0.018,0.305,0.305,0.24,0.15,-0.894,0,1.571,0,"2E3136",1,1,0}, {0,0.26,0.13,0.07,-0.3,0.33,-0.62,0,0,0,"232327",3,1,0},
                    {0,0.26,0.13,0.07,0.3,0.33,-0.62,0,0,0,"232327",3,1,0}, {0,0.035,0.2,0.13,-0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,-0.679,0.21,0.02,0,0,0,"777C84",1,0,0},
                    {0,0.05,0.17,0.05,-0.6,0.2,0.33,0,-1.07,0,"0E0E0F",3,0,0}, {0,0.035,0.2,0.13,0.665,0.21,0.02,0,0,0,"0E0E10",0,0,0}, {0,0.02,0.11,0.06,0.679,0.21,0.02,0,0,0,"777C84",1,0,0},
                    {0,0.05,0.17,0.05,0.6,0.2,0.33,0,1.07,0,"0E0E0F",3,0,0}, {0,0.14,0.19,0.035,0,0.2,0.675,0,0,0,"0E0E10",0,0,0}, {0,0.08,0.07,0.012,0,0.2,0.698,0,0,0,"777C84",1,0,0},
                    {0,0.05,0.006,0.035,0,0.595,-0.394,-0.6,0,0,"202023",3,0,0}, {0,0.05,0.006,0.035,0,0.697,-0.166,-0.24,0,0,"202023",3,0,0}, {0,0.05,0.006,0.035,0,0.712,0.083,0.12,0,0,"202023",3,0,0},
                    {0,0.05,0.006,0.035,0,0.638,0.322,0.48,0,0,"202023",3,0,0}, {0,0.05,0.006,0.035,0,0.485,0.519,0.84,0,0,"202023",3,0,0}, {0,0.05,0.006,0.035,0,0.273,0.65,1.2,0,0,"202023",3,0,0},
                    {0,0.05,0.006,0.035,0,0.028,0.697,1.56,0,0,"202023",3,0,0}, {1,0.016,0.04,0.04,-0.44,0.04,-0.865,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.44,0.04,-0.875,0,0,0.7,"1A1A1C",0,1,0},
                    {1,0.016,0.04,0.04,-0.44,0.31,-0.865,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,-0.44,0.31,-0.875,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.44,0.04,-0.865,0,1.571,0,"8A8F96",1,1,0},
                    {0,0.028,0.006,0.004,0.44,0.04,-0.875,0,0,0.7,"1A1A1C",0,1,0}, {1,0.016,0.04,0.04,0.44,0.31,-0.865,0,1.571,0,"8A8F96",1,1,0}, {0,0.028,0.006,0.004,0.44,0.31,-0.875,0,0,0.7,"1A1A1C",0,1,0},
                    {0,0.016,0.07,0.012,-0.05,0.29,-0.866,0,0,0,"33373B",0,1,0}, {0,0.016,0.07,0.012,-0.025,0.29,-0.866,0,0,0,"33373B",0,1,0}, {0,0.016,0.07,0.012,0,0.29,-0.866,0,0,0,"33373B",0,1,0},
                    {0,0.016,0.07,0.012,0.025,0.29,-0.866,0,0,0,"33373B",0,1,0}, {0,0.016,0.07,0.012,0.05,0.29,-0.866,0,0,0,"33373B",0,1,0}, {0,0.014,0.16,0.022,-0.5,0.17,-0.735,0,0.75,0,"33373B",0,1,0},
                    {0,0.014,0.16,0.022,-0.522,0.17,-0.713,0,0.75,0,"33373B",0,1,0}, {0,0.014,0.16,0.022,-0.544,0.17,-0.691,0,0.75,0,"33373B",0,1,0}, {0,0.014,0.16,0.022,-0.566,0.17,-0.669,0,0.75,0,"33373B",0,1,0},
                    {1,0.05,0.06,0.06,-0.3,0.43,-0.71,0,0,1.571,"33373B",1,1,0}, {0,0.014,0.16,0.022,0.5,0.17,-0.735,0,-0.75,0,"33373B",0,1,0}, {0,0.014,0.16,0.022,0.522,0.17,-0.713,0,-0.75,0,"33373B",0,1,0},
                    {0,0.014,0.16,0.022,0.544,0.17,-0.691,0,-0.75,0,"33373B",0,1,0}, {0,0.014,0.16,0.022,0.566,0.17,-0.669,0,-0.75,0,"33373B",0,1,0}, {1,0.05,0.06,0.06,0.3,0.43,-0.71,0,0,1.571,"33373B",1,1,0},
                    {0,0.03,0.03,0.012,0,0.385,-0.846,0,0,0,"35FF6A",2,1,0}, {0,0.12,0.025,0.012,0,0.1,-0.906,0,0,0,"8A8F96",1,1,0},
                }},
            }
            function G.skinNow()
                for _, k in ipairs(G.SKINS) do
                    if k[1] == Config.NVSkin then return k end
                end
                return G.SKINS[1]
            end
            local function rgb(h)
                return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
            end
            local MATS = {[0] = Enum.Material.SmoothPlastic, [1] = Enum.Material.Metal, [2] = Enum.Material.Neon, [3] = Enum.Material.Fabric}

            -- gốc (handle) là tâm đầu, mặt hướng -Z. info[phần] = {weld, vị trí, lật được, màu mắt kính}
            function G.build(parent, skin, scale)
                skin = skin or G.skinNow()
                scale = scale or 1
                local info = {}
                local function part(name, size, color, material)
                    local q = Instance.new("Part")
                    q.Name, q.Size, q.Color, q.Material = name, size, color, material
                    q.CanCollide, q.CanTouch, q.CanQuery, q.Massless, q.CastShadow = false, false, false, true, false
                    q.TopSurface, q.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
                    return q
                end
                local handle = part("Handle", Vector3.new(0.3, 0.3, 0.3), Color3.new(), MATS[0])
                handle.Transparency = 1
                handle.Parent = parent
                for i, d in ipairs(skin[4]) do
                    local color = rgb(d[11])
                    local q = part("P" .. i, Vector3.new(d[2], d[3], d[4]) * scale, color, MATS[d[12]])
                    if d[1] == 1 then q.Shape = Enum.PartType.Cylinder elseif d[1] == 2 then q.Shape = Enum.PartType.Ball end
                    local offset = CFrame.new(d[5] * scale, d[6] * scale, d[7] * scale) * CFrame.fromEulerAnglesXYZ(d[8], d[9], d[10])
                    local w = Instance.new("Weld")
                    w.Part0, w.Part1, w.C0 = handle, q, offset
                    w.Parent = q
                    q.CFrame = handle.CFrame * offset
                    q.Parent = parent
                    info[q] = {w, offset, d[13] == 1, d[14] == 1 and color, scale}
                end
                return handle, info
            end

            -- lật cụm ống kính lên (k = 1) hoặc hạ xuống mắt (k = 0)
            local function flipped(e, k)
                if not e[3] then return e[2] end
                local HINGE = CFrame.new(Vector3.new(0, 0.42, -0.66) * e[5])
                return HINGE * CFrame.Angles(math.rad(70) * k, 0, 0) * HINGE:Inverse() * e[2]
            end
            local function setFlip(k)
                flip = k
                for q, e in pairs(wornInfo or {}) do
                    e[1].C0 = flipped(e, k)
                    if e[4] then
                        local lit = k < 0.5
                        q.Material = lit and Enum.Material.Neon or Enum.Material.Glass
                        q.Color = lit and e[4] or e[4]:Lerp(Color3.new(0, 0, 0), 0.75)
                    end
                end
            end

            -- cỡ kính theo bề ngang đầu (kính vẽ cho đầu rộng 1,25 stud), nhân thêm phần người chơi chỉnh
            local function fitScale()
                local head = plr.Character and plr.Character:FindFirstChild("Head")
                local width = 1.25
                if head then
                    local mesh = head:FindFirstChildOfClass("SpecialMesh")
                    if head:IsA("MeshPart") then
                        width = head.Size.X
                    elseif mesh then -- đầu R6: lưới đầu gốc rộng = cao phần x Scale
                        width = head.Size.Y * (mesh.MeshType == Enum.MeshType.Head and mesh.Scale.X or 1.25)
                    else
                        width = head.Size.X
                    end
                end
                local user = math.clamp(tonumber(Config.NVSize) or 100, 50, 150) / 100
                return math.clamp(width / 1.25, 0.6, 2.5) * user
            end
            local toolScale, wornScale = 1, 1
            local function num(key) return math.clamp(tonumber(Config[key]) or 0, -2, 2) end
            local function headSpot() return CFrame.new(num("NVHeadX"), num("NVHeadY"), -num("NVHeadZ")) end
            -- chỗ bàn tay nắm (mặt trước kính), cộng phần người chơi tự chỉnh
            local function gripSpot()
                return CFrame.new(Vector3.new(0, 0.18, -0.66) * toolScale) * CFrame.new(-num("NVHandX"), -num("NVHandY"), num("NVHandZ"))
            end

            -- tiếng bật / tắt kính: hai tiếng riêng (WAV mã hoá base64, tách từ video Evade)
            local CLIPS = {on = "UklGRtZSAABXQVZFZm10IBAAAAABAAEAIlYAAESsAAACABAAZGF0YbJSAAAAAAAAAAAAAAEAAAABAAMAAwABAAIABQD9//z/+v/2/xIACADw/xcACwDi/woAEgDq//n/DQAFAPz/+P8HAPv///8SAPT/9P8EABUAEQDM//P/OADR/8b/LgDe/8j/GwD1//j/BwDh/+7/9f8TAPX/3P8GAAoAVQADAKX/WwAHAHn/MAAkAHf/CAB9ABMA4//v//b/+//y/xIA+v/h////FQAUALb/MQCJAJz/4P+BAKz/iv+dAC8AvP82ABgA9f8ZAB4A4P/x/x0A5f8AALX/uf+mAPz/OP9+AEoAPv9wAM8Abv+z/0QAFAASAOn/AAAsAAoA3v/s//b/HwDYAHIA+P6i/3oAFf9Y/7AAhv8r/7EANQBq/7X/lv+N/5z/2//r/7X/FwAVAD0Alf/1/sUAFwDL/g4B9QAK/1gA/ADW//L/6f8FAG0APgAMAPP/9//1/2cA+P8I/4UAFQHG/u7/pwFo/5z/nAHf/+n+FwAYAPj/yv/8/xQAw/9bADgA1/8r/wX/vACb/8T+iwG2AMb+zQDNADT+TP9tABAAQwDq/9j/AQAbAJ7/tv8nABcAnQHPAOj9t/+eAYP+df/YAeT+cP5HAYwAGP9G/2b/zv+n/4n/AAC+/3r/VP/g/vb9E/9XAikBov62AZwBh/7uAK0BR/+BAL8AWQDDAHUAkQAEAEUAaQA+APL/aP7fACECRf6q/5YCXf5M/uABvf4z/aL/eP/f/3f/Wf9xAIz/1f8iAJX/b/8nAAACEABr/toByv8w/NwAuABU/VUAeAEDAOn/mP84AAMAfADWAGz/TAClALkBngHI/VsA7AK9/c3+QAOf/j/+swIfAff/9v8xABcB/v/A/6L/wv8TAMH/Kf/S/BD/uwNJAO/8MAKxAcX97gJpA0D+pf8hAZQAtADtAP0B7P/T/wYBlf90/8n+WQHTAV38yP67Arb8+f1SBCr/Jv2gAID/tP8y/3f+GP80/8v/F/8K/2j/AgE6Ann9lvxGArv/dftCAz4CaPsKAfwC5f49/4r/VACg/x7/QQEC/zb/CAGrAAEAf/xyAEwEyf0PABwGnf4G/xAFdgB1/wICawAbAQcB8f+7//H/BwLxAMH/1/w6/SwFvv+l+3wE4QE++ykDZAMA+3H9lgB4AOT/Hv+8AYkAQP9qAXoAzf6P/t0BBgEd+oL/ZwVJ/HP9Mwal/FP65gGr/wb//f8W/2L+Cv+sAZz+Kv4MABMCCATQ+6P7ZwVUAHr68QT4AoH3nwDGBCP/uf70/qkAfgAh/53/AAAMAMgAEQDu+1z7JQNiBW39RAG9B+/8tv11B/j+FfzSAgAB6P7yAIQB7//x/gcCIgEt/z3/1f9+BlwAU/rkBEAA7fcqAt8B6/cq/QQAWf77AIf+Vv87ANP+W/+m/nT/gf/pA7IDcvqCAOMEJPrt/LEE+fqd+rAFQQLA/QYAPAFGAN/+LAIBAVT+cQHoAtQFp//V+7QGTwCz+LwESgPv+CcD+AYs/2b/wP/8/8AAwgCP/p/+qgF8/+v+TPuC+foE/gUO+g8AFAcQ+4H8NQn+/5r57gDwAjT/3P5dAkgBSwAlAUABVgBfAUcFOwb5/R74ZQKe/sD0iAF9Azr3r/5LAv37C/9O/3n8/vxy/7L/kv1jALMA1wJ8AQv5VADxBbf5f/7WCP78vfzcCfIEwf85ACMBsAEV/zoBbgF1/yIBvwCwASD+2/t/BacBAPvABsoDDPrQA1sFTfv9/gMCmP/w/lIAawBu/VoB/wDu/XD+X/hYAY4Hhvn0/wgIYfoB/VwHjv6n+Er/NAJ7AC7+CgCAAIoAEQHv/7sCYQEiBG8H2fvF+NsEFQAL+LUDsgJV937+ewWH/h790QCf/pz8m////9n+TAF/AdQCGgEK+lQC1ghn+77+vwlv/Lz6/wcyA3T/3gDy/3ABdwFDARcAtwFIAYv/MAAu+zr+WgiJAnf8pAg+Awz4HgSKA374w/1mApQBBwAJAKkB5f4IAPQAQ//VAGX92wG8Bgn6y/yHBZb4h/zTBRz7pPkDAFX+Tv9Q/zr/TgDO/i//ivzv//P/kP9wCiT+0fcGBsH+I/iaBNgAc/h6AZMGRAFT/Yn+NwGO/xf/bABWAN4A/v+CAw8CWflhAzoIHvs0/1IGNful/OYGJwGk/GUAYQCyAMMABADl/ssARQAx/nIAv/kL/Q8Kcv8o+RwG/QBG+H8FTgR0+az8gACvAWYAVf6V/3EACf8x/sgAgQCrAdsHTALb9pT8ZQLy9gD8WwXh+fz76QMo/0P9PP7K/aX+u/6+/h3+R/99/1H+GgMN+yL3XAUQ/975pAfTAgv8OQbqBbgB7gFw/XEAPAKy/78BvQIcAsb/AgId/pr1YgLXBuX8ZARkB/H7xABCBwf+zPvX/1wB8wHx/i0AxwAmAC4Bxv7R/+H5Q/ryBnn9B/pxBqz/uvuEBqEAP/ko/oj/ZgB/ALv9y/67AT4AW/2KAcQAEgCDCSMBdfSMAWEEafo6AFIE//lU/PUE1wH8/aH9vP71AFQARP9LAQ0AWv4s/1P8DfeO/C0KSwMD/jgKPgTH/LwHTwSf/1MFDQLbAaUFSQJUAXEDiAJ7AE8Cef0Y+K8EnAbq+nEE9QVS96H9fQMr+cn5xfwC/5oC7fx5/a0B/P7b/Qn/6f+s/ZkBdQeN/GL68gSi+773JQTr/bf3JAEYATr/FQCs/+gApwG4AIr9ewEwArD+aAlYBVb4aQXWBTT4XABQAxb6H/81B0oEKAEZ//D+cQJy/3n8MwJrAbP7DQEW/p7zSP2BCfP/0fxaB5MC+fy2CL4Fh/qAANUCrgGWAiEBDgLFAZcAt/8zAVn9lfmRBPsC0vV1Ab8FmPZj/kcGQvqy+3f+dv3AAG/8IfuUAJ0AJPzU/pQADP1mBkMHR/ej+ccFG/pW92IGrQAY+UsC9QKf/a/8Xf9EAWD+9/1g/7IAkwCL/qMBC/4J+bcFagW+9koClQYQ+qUBHglzAXoBgAEY/pv/kf9v/uwBWATr/kgBrgGP83/7wAbx+7//0gpS/0P8PQgyAkn21vohAMQBq/90/j4C3v/O/oIAq//E+yj8agXO/8P2YAI+A6f2gwAqBQv3CvzfArD9BQCy/3z++v5/Av4Ao/zz/7/8TAXeCOr36f65CVb7MvrlBrz86PhiBVkDTv9H/sv+aAI5AKD9VgA+A23/Q//Y/ST08/r2Cr4HSv2aCAUJC/rYBG8J4PvH/50FpAFAATgBLgNeA0sCAgLD/8IBMP4nAs4HOvlh/jQLt/fa984IwvzG9pv+Z/uS//L/1Ps5Ae3/Mv5r/3j/8PxRALALbACr+eQGDv0U8YkDjAIh9LQAPwbo/bD/AwCOAMT97PzbAvX9ZP4aAZYFlAgG+xED4Qnc9/b8pQkP+aj6oQszAub+nwP+/dj/ywDz/pP+QAL5AHT/2wHn80P5sAwJABT58AjIAxn1hwiaCRn2Of17A+IA/AG0/2IBTwM6/5wCpQNV/5kEngtRBejz/vkwBnvyt/WGCtv2VfT+BFT6/Pmw/5z56PzN/G/9E/7o+3X99P8uCN77iPWiCZv9tPHvCycI2vRNCSIL1Py1Ah0CawNfAtH8NwSQBL3/LQIdBFv+ZvZjBOcJb/eyAqQQkPhf+wAPkf1/+XMG2v8Q/X//0wAkAmf/TAEmABr/a/h7+CUJzfvL9OwMWgQV89cKFwm+8Oj8QAEI/AsCCf/MAJ0BQvysAFUEF/1gAAUP3Ae59DQAZwlT8cX12AwM9EHxXAmp/rf6FQJM/lv9+vqWACsDvvkl/jUDXQSm+9/43w6wAC3y4g4gCGruXAl2DSf5rgN1BFsCkQOr/nwDswI9AP4BgQLi+4D27QnwDiD3nAP8EPn0RPlpEHb6hPYXCNsC+/rp/W0EswPf/KT/dQJk/JX96QMGCi78MfINC2MAaO2TCOEFEexT/14FcPea/+oBFv5w/ZL7wP5UABL//P5sCd0I6ffLAqAJFfAt+MAMDvam9A0PaAEL+lcE4gJ3AOj57v+zBYX8Gf9cBrIETvtS/BsMkf0l8FcNZgrV7okHBxJF9Uf/5QTS+/AAMgHEAtr+3v4JBDIAf/tA+Z4GFAm38mv/MxDU8qf4KxW0+SLx3waVAIP7fP2yA+0EF/vY/xkH8v7uAP0Mmgo4+KnvugivANvpqQlPCITqQwFECOL0//1LB4D/zPV6/OwFqv02/lcDDQCA/bv0rwLmCwvwgf/eFAT2XfiOEsf+zPkBCVUGTAIa/NsBCQRF/NIAhgLrAAz4uvnQCvL7EPQLEvgJXPNaB4QMGfPw/V8LLv0f+0sFmAeP+wz9jgMf/a35+PeeAjgBT/BEA6URH/Lx9kwTlfqy7VIIRQPJ+p8BbAGg/zn9Tv6iAQYAXf4BCsIJAPX09isNMwI96ykHPwjf6asAqxA6+FT66QeYAXf1hfmhBuX+uvkpAhH9AvD+8jQLoxG29f3+pxp6+S31SRjbAyH4kA92B83/3QKVBV0CvftkBF8DSPvL+N8AjQ/B/WLzehDTBBbqvwYACK7sG/0eCq77RPdZ/8MGevu3+RkEefx/+w8BjAcJBH7w9gDyDfnrMfNCED75HfMUC3cDBPi7AoQEbvps/J8F6/5aANIEzQVeDcr8/Pq9EHz92es7Cr4HAu2fBNwTOf9B+WoCFwMe/FX95QEnAMj+n/2F/4z21fCMCjgKuO+O/W4TP/pi9fwVjQiv8kAGbge2+roCiAisALr9zAVYBM3/SvuxAX4MQ/Zc8QoOdwTq6KUFgQ857dH2rwZa+h37Uv8E/879bfxLAB8Avf9tBsYLfP/07Zb/Xgt97n/1dBSn+3fzgQt4ApL1CgHDBd35cPczAwMBvvvSAj4A//7w+vP5jQ2nAGXxUxBjD73xYwYZEIz9Pv9nAx0DXQI5BMAEDwDuBEcAzvyL/r3zaALFCBrwTwLFFaP6HffTDvcAIfHn/bcFr/wD+WEFPAMR/EsDT/7o/WT9wPrWBcv2S/YRFCcGYO5wAYAKjvA39TwIrgH//A0D+//D+r4BHv5c+bUCdQMZCJ0CnvJ2BhoR+/Jn93YPkflY8DMKUgrI+tz8TwY+/gP7zP/8+wn9lP/T/BX4qfRt/5UPBwHJ9KcMtQsf9PwDmQ9E/Gv+zweUAVIA8we0BQH+eQUCBSj8lQIt/2MDXwll9M78qg4e9wfyIgi7/BHyCwEgAkH8RfgQ+yUAfP5gALL8WP8RAtr9rgjY/jv3ZhFZAwHtaQB7BInzBP4ZDN8C3foCAN0Dl/pB/iEBjPoWAzsEFwdqCSv6UgP4DW/zW/eGDQL6DvbvDn4LBfzz+WECggAg/sMBBfsXA6IEQvuW/qL1Qf2IEcn7g+8rDYYHe/UFCLMOXfhg9uoE7wEC/B4BdQJJAaUFAASm/wID+wRsCJsAYfDu/ucKWvWP9lAJ3Pyp8doAZwBq+Vr7Fvkg+owDTAH09m3++AGV/VwEYvno9ToNZAIc73IGnggF9oICqwsGAsn+jf6fBAcHFABv/ssBCAMG/jYCAwK09xgF0wlw9CH+LxIlAcH8Iwu9A0L7hvxuAV0EYAAoA6EB1ARCBbv6O/5J9Xb33Q9//KXsAQ3WCoD3Igb/BG70WPMjAGAFMf3F+7X+NgNOAtj6OALoAuL/QBFuAbXqQQVnD+L0//YVAzP22PLTAoEEHfuJ+nb9aft+/GkAifow/X7/4QEnB8r1VvygEGcBkPZwCIcGjPWuAWULxwKxAggD7QNqCMMDPvqqAdEEgfrE/tL7C/iHDa4KMPb2AjAOd/rE/CEJ0f1S+Vb/MQP+A7H9/PxVAk0Dr/8t/U0ArPwI/q8JTv1B9v0HEgHy8ksC+f+z9Iv6Rf4VBBv+sfVz+mz/cwHq9jr9eAZw/RgMbQa47osH+g6G9Nr3pwIf+Iz6GQnTCz8Bsfbn/dwDH/0J/TYBjwPc/yoCUwhC+DIAJBIr+SPy2geEBoT9ywfhC6oCavwZ/sMCVwICA5H9if/pCG3/nP9b+KnzaRBqB0buMv9zCiX6Dv/zDTYACPdK+tABigUm/En6OAH1BJz/DQAZBLAAGQuvCtfwufZxCDz6qPO4BfMBifZA//7/I/7+/P724fpX/tcA4v3S+vj/3fygBCMAt+4/BvMKXvZ+A58LJ/3aAeEITQWHBB38VwCyDLsFGv2LANgFEvzt/TYDAfNt/oEPkPbp9fgMPQYFApoOPwPu+F37B/7zCIADhf7BA/sBbAKw/rgBxPeu7AIHXwOM7I0ClAkB/NAD3gZ+9fb0TvynAZEJYP55+csCHwNn+9H9VgPb+pEKhQ537U74RhKh/CH2Ogb79yrvMQJ/BE8BKf1T90ECCwL7+E/+wAHC+jX7swNh+SDzGQ7lC7T13gkhDUz31gJiCkb/NwbmAYQAIg6UBP39HgJtA8D+sAHXA9nxDAMxFNr1LPrGDu/57PWxCu39EPRL/qf7AQcLAzrxx/9MA9f7sf/mBQP9EvgXC/8ALu8BB4IDce6kAEEAuO50/24E7QBLB9n5KvbwApEA3vucALkABPlDCtwPc/Ed/JYUlfr29KMFWPfk93QNlwV/BKcCivUgBygJNffR/oQFoftN/cgFgvP68swQkgmx8B4D1QgW/OMOCQ9a+zIGfgNb/kcMfQAP/vUIq/9J/20H6wKB8QgAbBGt9Rf1ZAux+OH4+Q2X/qv33wCv9JgAAgIb7a0AMweA+JEA6wU3/ID+1AzX/DHuzwMEAjXtagVMB8XvxwN6Bvf7cARY9Qr5agnK+8z8SwXL/wX8pQSGCVb0y/tfEWD7sPseEpb/5v5mEP7/rgDgA8DzdwihD2b9dQWEBtH7Hv8lBrH25PLvDLICYe46CEQKmPfeDE0IIfHV/Nn9of4fCkT7WfxTCqz9FfyDA7n+9fMj/lQJgPae+9sN9fpc++QNdfZc8c0BnfQ7/48I8vZ9ABcINvkp/DMCEvtKANsNbPrf7WgKXwh+8tYHxQZC6wj+BAbS+osJRPyF+9AP1f4I+ZEDMf39+6n/Vfe+7wkDSxSJ/vb8sBPO+7n7RhEN+8z6LQwg/hIH7xHaANECVgMe/CcBHwTn+sj2AhHTCG3whAlrBp7oOgHGAZ/rMALmANL4MQr994PxlAFt+iz8jgOc/Ob6wwl1C0/x1/xNDuzxbvcrDjLvS+/8Clv/+P0MBrD4NP12BAEBiwFGAE3/SgLODuQC6PLiDRMG7/DyCYYDH+mzB28PFfq/CPD/b/TkCVoFCvxsAzUA4Pz+Bb36Ge3LCcgTG/Pq+VIOS/QQ+3wZyv8t9+AINwC1//sGBf6O/6MDWAIpBBwAzvyoAesMWv7e7lEHcwHu6R8J2w0T7lMDNAW67koD+AIR8T785Pwu+SECO/2+/GoMaAfG6Rb59xDv8RP5PRTq9jD3GBNXACj57QM5+cT+vgRTAxYFWPpo/kgHjwIs+OD2uAyXAGzu6A9QDoTzbhBBEh7wY/4KCe73cgP3CTYAqf/qAVUBdACO/oLu4v9VERnwPv72Ezj1V/otFef1L+1lBwUAN/+sA4P9Jv53/usChAVv/hb+Vg3jEVX1dOzNDC8D1O4wCtwHMuRn96gJEvMN+BIGPfbX898CgAFX/OsC7gI6BWYDP/Bm/zITg/Zy/WMUcPN67wsUUwH29BwIlv9F/FYIhQUeAh/+rP2rCW8BHO+3/LoX6ggp9LwPagiU7DwG1A4n7w772xBy/1j8ywiBARH3nP/3CkL98/qu/ucCcgtd9Cn9SxGZ7bft0Q1M9vfrgw6cAAD1mQWh/rj1R/lLAPYBxP56/OkEdRLN/OLvXw+DAozq+QaEBP3q5gLKFbX6M/gmBq0BFPYxAAwOsPrp+iUIbgQoA7H6cAaqDbzvk/jNEcT0bPJDGQcJXfTGC5YHoPWyAA8KdPzY/XcFlvzB/PX1HvkPEywBJe+6DCYCiOxLDVgU//NW+7kO8gIi/EsFTwXb+Dn+TQqG/2n6WgqEEgUGSuyB9tQKN+4l8uENfvuJ8TQNzALo6tQAUwT37pb1zAju/J32CQSpAGQFl/pO7RMILAGX7bUOHQ989vUK1xId+MH6cAgtBCoCQgYCC/P/o/mtA5oFwf0p8sIA3w1p9gf+HxR2+WX4EBSTAl/uDwaoDK/5BPsvDHf+kPBoB1QAbfZc+lf2dAe7+/fuww3fBSTq/QkJDXTpcvV+Bsn+6vwBBb0CYvYxAY4Eif2tAOgDUhHBB0btK/8tDvXymvt0Ea/zWO0MCb8GBfKw/E8MFfsy9KIMOgSN8zgEugWl/sT0H/keEvsDePUdEEAJcOs/ALELD/a0/tYOrf9a+r4LeAbA9lgD1gRL/jP8N/VSCzsSCvkYBAQOQPFP9IMNhv2E8VkIOg6c/l78kAMy/s7z1gMyCRf9pv1YBBIOaPr78NwKwP4T6Lb/zgSh69v7sA0++ffzdgPz/1rxrABuCI338v6gAfsJzAhC7ysE6gzU7cX6mBKP9WrytRHbC+X27PpyCF3+APuMCI8Favyr+8YAxfzJ6j34kRQ8/XLyyA/MBXztaArLGPb7wfqXEBIDhvL4CYgLNfZAAvQI1v1I99H2bA3ZCL7tBQIYDLruaPh3GbUBKfC+BbcGQvbM/N4Dwfcp/LYBD/40/wb9gQxPEkbzYO93CBr8k+4sCj8N4PDgAAYP8fSO7T8B2ADN8if/Nwg7+qT8fQK1BtAB+fDBBaAMVu/T//oaUgI++XgVMghI9r4BfAiDAEMBoQtqAd4BJgMq/jYHS/L19acTdPva8xUSegeF7xgG/hOy9HzywQolB1/1sgFgCKX2zfpSAmgBPPxq9acJOwPm5bkBQRF884v5sRZ4/1/lDABXBX70xP2CB1z4MfzyBGb5IwC0/ycHshI08q3xRBCJ/lHzjQ7sCl3qH/lkEDD6oPKtBOUDGPns/qEDPAGc/ez8g/9p8hvtqwm2Exf4ZQPWGUH99vPZD9YDXPbSC64OzgHIBN4LBgE+AHkFH/7VA3z7RPrPESAAlvT+EuAAneSW/eQFBvD49vMG7AQH+q364gHQ+mr4Ovjn/30BefdpC1IIL+4XAmANYu3y85YM8veY6jYCWwWW9UH37QLM+7v5VAYqAEMELwSJAqkRJ/pm+A4U1vuN7KEMognE7nMAeBQ0BHP8oQJwBfL////1Al0GRgbM+qYDe/dt6cMMgwzE8uMBNg889f30QxOeBWb0+AYSCzIB6/5GCI8Ep/oA/6H/aADH/EID6Q6i9xrwWAw6AOnqiAfmCVvyZv+hBJH6hfo/+fH9SPxA+VX4LfwwAmn6Nwf7BAjtGwIlCCTs5AAbFhD9bvvfCmUDfvlg+FYCJASO+V0B5wbcA0sByf24Awv4/vh0EG/9BfVGFbALs/q6C84L4/59/gkCfwWYAkwA2gL8A0oELfqy/5oCYfGcBxkIS+57CI0SsfJp+4oP0f6v8nD5xQORBDP5P/49B0/90PfH/94FfQG0CmIPO/Lr87EMU/zp7qsL/wUm67v16vuo+eD55fVp/Dn6UvpqAKj9SQGzAjkJZP9N7BIHSA0s8FsCbhYo9pX64Qzr/x8COv2XAb8NqQAnAwgKNwXaAXT/Cf018sr/qxOP/ZP9LBieAQPwfwk7An756AEx/2EK/Qeq//EG5P4B/av90fi3/cX87QosCPTtkAV8DbDs8valA97yYfiG+uH57Qfq/OH6YwXZ+VvzXPkWAYMAsQUDDe308vnrEab0F+9rDnAE5PePABz+pALSAUT3JwVEA3T3MwZvBs39KALABtH/tvODCEIJ6+3sAPMMr/Ni/awOcwMPBLn+6P7mDz4BpPzSCL4BfP5rAWX8hfTXAs0Q3vMV9V4U3Ps37ksPOAPx9lYAIfuEDfUKf/NnAtwDAvgbAS0A0P64CwAQ8f0e6oEAlweY6zX+9Ax69JL+U/389bwHA/o69a8BqvaE9pz9M/1pALgFCgPr8Y74ehHM9jHxCBhmB3v7Bg5J/vkH4Ag78NYEMghd9kAFDgylAFH/6/6M9of4kQw1Bgnv+woME+Dzd/yRBFAATQxL/cn5/g2n/3P9wgfy/Ar8RgMs/vny9AJXES/0fvScFNv//PKTCzr+ZPWEAUj0GgKtBnvuwQH4COT1nf1iBsv+zQlXFTb7V+3cCFcHu+1AAakLZfa3Ae0B6PPrAdf29fWrC9/5W/m/CY0AlPv/A1b/FvHc/osSmfsr9ngUXwEW8loLXv2W/2oK2fGHA+oONfdkBUoPRgAKALgBevUz+gAQDAZS8fsONhBu6wL7sgHY9uUI0Ptr+SARh/7R+LkKZ/uP9ssDgQI++zAFuw2p9D/1YBFD9yDtkwiN/fX4owIN9ZAA7wb/8yUAawgX9077Fgfi/i8A2Q/P+lnuoA+wB7/lhADMCW31FQMLBF39ngdY+uX4FQzX/xr4XwkuBVb5C/8U+BfrHAXcFKr4q/U7D+EBvfVwBssBcQSjEYgArAJbDCYB1AOBCH/8M/2KBtX14PeVEZwDofCtA3YHOOye/nkItfM/BPwAzPdeCfn79PPeBKT8uvHn/2ICcf4lC0YI0PPO9qgFp/V48dkL0gHI/BIJu/gN+xkBRfT5/aMBKPjy/1IIUgHN/FYHzv1s8SoKTgpT8JoFCRFU+OIH/AvP/UYKkP+K+pwHvP2I+7EJUAr3/wMAs/698ewC6w/29Fj8shO//vf38gSH+x79VAhxAXwBYQFW/AMCzgGl/Kv69gBX/IL1AAnF/6PzTwsKCRHzmwG6Cqb1q/1DBPb4FgL+/ZP2ewHmBSj8svzaAyb/sQcUBaXvbwD9DRn3LPdUDIv+f/hsB5z+9Ppb/472C/tuA9n9vf5qBvYB1fqe+h317faDDPwKavipBNoMKvfmAHcLkPwXCFYLCv5lBYIGqAIgBoYG+/6E/qIB7/jhApcPXPhe+cEQQPwz8oIHWfcx9K8D0Pxs/+oB8P3d/7z+9/l19qr7G/2+/e8IOgHc87YGTgVZ79T/8AiF9aoAWgYL+OP7pQFE/p/6tf9VACz6igKvAVAGIg4F+UT8+g3Y9232Dg2i/OH4lw+fBGT+DQStAOoAkgQXAxr6PgI7B/H7yf2g9lf3kQ0IBLHz5QWSB/v0lf/LCIr56v/gDI8E+P4HBA4Cvf67BEIAe/q4BLD/gwBBB4b0APimCfH5pPPXCRYApvNZBkj/KvjiAPL9ofiz/LL/HPXF/BgCM/yuB+r8w/LsBPkBw/LYAlgMhPb4AAQPKv0A+qQAZAAs+1P/5QG1/bcG5QSb/bAAR/n8/BsKLv3l+7EO0f+d+NYTugjz+iEIDQSJ+5UAZwaE+jr/iQzO/EL8lvq99A4JsgQp9d4IMQvg9o0BlAeo85n5WQd4A7v8v//X/sD4FAXtA3z4fwCIA0YGuQXf9YL84QyC/On4nQvcAG30OQeTAPXtjfqPAtT0Kvr0B5T4R/q0CAgAIwb1/wv2xwfMAy730AYYCvb1Lv28C4P6DPhGA0sBG//9B38EmvxlB1sFkPym+LT1bgVfDY3/PABZDNf77vM5DN4CQu2eBZsNYPuZACwNFAAY/ZIJCP0f+PwA3f9QCBwBcvUHBUADD/P0AJkFmu7Q9kYHKfrs+k4GywFp+PwCPANw9j38CQBUCa0J1vcG/+MH3fdf+H4KXP0t82YNngo+8PP6Hwoo/Rv6wwoV/Tf2WgcFB6oFfP7p+xUKagD69OEFQwN98gMEEQ8w+Cf6+QvtAdP6YAiKAun19AXZBWD8MvkZ9N8GLQnV90L/xQh8+EH1GgvzAmrvLwSOElP/4/2FB5L8SvuBB1gBSPqzAX0MQwvt9+HytQRV/j7uzwOVB+rvFPz4DYL2n/ETBZz7u/GgAA4DK/ce/YsDagMD/uzxoP+TBsn1pf7rDRH9I/ahCwMK9/ZHALYHm/xT+6UGNQJ0+HkEtgnBAWf2Q/lkC+4BSvkBDEYF3vCnBwoQTPNO+PIPsQKm9WoFbwYu9HoBLQuk+9P1qPRjA7AERvITAmAL4fd5/ukLAflH8JcCjAcE+gj9+ATI+rX6WgdaAnL7S/+kCoIOHfkJ98MLfAKW9GAHcwiz8R8AixAl+UPu6wOFANbx1QDVCHr4t/mhBjQHTvze83wHyAv+9dYCcBC5+IT6CQ8sAUf0OgQQCuH8+gCbC24EM/6jBT4Gg/779x3/yg3NAUf7wAsjAXjvzgXFDOHxxfVxC+MD/PayBG0L/fr7+3cJ0P589qr9xAljB4DyeAAgCtPvDfp/Dujye+2mBRQCAPUD/VEHc/sD+VgIQQEo9Wf+qAeZCe/7gPkfDL39xfPfCAED9/FSBbsR8v009D4C7AVe+kIBUQmr+nn3BgXtBcn7PfU9BwsNEPKm/b4PxvgN+gsSDwCT8/4GcAzp//v/Zw3nAm73vwc/CEP5k/bKAHQMKvwI9l8Mjf8p8HEGXQep8m/7XAcAAWL5ygC1BXX3EfkdBa3+AfowAXwKGgV78C77FAka85z7ABDP+bfzCwvIBLz1tPoLBCf6K/EsBNsEuPR3/egGtQNP94X4Fg3j/v31ehB2B4j1Rgq4EPj/df0rA1MEkfygAtwJsvw+/aoHpgb//En0CgLaCEz2SwBYDcP5D/z1DCT8+O9JArsKigFl+z4FJQQ3+G8DAAvW/FX0SP6IB6T5rfZ1DsIDivIxCGUG/fDt/aIG1v5D+zP8JAHq+QT8UwbN/pz6mQPHCbUBSfTW/jQKIffo/SINO/mk97IJcARM+rb5Mv6AALP3YADOCZv6w/r8BDD/nPOe+AMOkQQN9iUN2wYr9VIInwnX+u4BDQQLBksDoADvDXUB3/sLCfEEUP2s+SsF6gjM92ABvgoq9F370gcF97z06fqcAK8E3flu/gwGQ/oo/s8F9f1b9lb/cgqa+tT1Dgn3/o3ydgVcAK30dQFrAzb/Yfsu+dADfv6E+UkGXgBH97j/mAvABHn5JAUwBsn0Sv+5B4/3uwAXC2QFwgJA+Xz9sAeH/6P9OAZW/sL4pQPWASP16f1HC4P9RPfPBq0Arfr+CNUFMPoH/QoAywbrBqH7SAbZBDH28gRYB6j5Kv1DCvgCvvQ//w0F6/aO/0AIg/jp/a0Aq/k1BRP63fZVBYD51fiFBLz8J/nFBPIHVvjk9ioEM/yY9z4IK/6d9+wGmwHXACD/UfScBCIDYPMGBNEEffcWAKsF3Pzi97YFogVe9iYDCgqV+LEHaQzP/tEIV/5f+10Km/1d/TAGR/3h/B0F5gIK+Ij8MQg3+Zf5mQvI/WD9QAuF+0T5GPwH+oEJYQXa9pcCBwWE998BCAnv+876rwZ1/lv0wgaWBE34EAWmBBX2pv5sBDv+hgR/+uD0+AEh++D5oQMQ/+P6GgZrB8n2C/4iCkb9l/x6CPT8RPi8BhIAkgH5A4/10QL7CF348gA9CZb6igGnB/j2evlKCk4Go/uFBYwHK/kBBTEKl/h0AdMDff3eCpEArPzUClgA2f3MBl0B/v1gAjcGQPti+fIIn/wU98cIPfja9C0CvfdrAxgIDvSdAEUH9vfK/cMFsPwL/eUG6v/i9rUIlwXu86oCAgPk8w4BLwabAIAFhvtJ+cYFgfzm+5QE1/7Q+wAEWwdZ+9T/4ArD+oX5fQbm/Kf6nwq+At//twR9+dUBVgnr/Av+1gZl/ln7yQde+eP3mw2WAgf2vQUMBev35gNKCm/7xPwbAGgAwAebAEj6fgZ9Aln65AVYAij+dQqqBYT4BfxqBF36Q/brA/n8qPTxA73+E/srA2X25PicBBb65/lbAwz9xfvaBpz9F/XdBFIEq/VtAmQH4/cAAoEJnf//BCX+Nvp6CCcAXvoYBrkBcfpRA6kCz/iZAEEIXvzM+80IVgBS/V4KWgKn+yUBSvyZAb0F6vxQ/iIEbQHV+6MCnv0F9K0GiAJE8s4EpgcJ9zEBqwZf+c75yfoQ/gUHAP6Q+XsEFQPw+NEATAbN+j8H7wdN86D+gAmp+qj5gQS+/Hb2OAITBVoAIf6b+cP7LwA4/dn8nwPb/x37agaZ/zj3uQZNBXP4ZQPUB1n5W//cB9v9sgCm/637zwaSBHf7swT4Bwn87gFdBNL1cgPmC+T85/46Ct//AftDCG4BX/m9/i79EQPHBM37Ev9gBIT/If7+AWoAQ/2jBVED0/awArYHxPWz/L4DPPjG+xb+LvsBBQQAmvkgBOgDV/pi/fUEIPyr//IK8ffg/KYMZ/ww+fUGm/6V+BYFTgdbBnIBnvl7AkIDNvybAIkFUv+7+b4D3QFX+sYGigN39qMAywbO+Ob+7Ae2/UP95f5r/4sGOQXH/3IB7AXM/qX/TAYu+C/+oQyL+vb5wQhL/p74MQdjA976Qv7z/Z4DkgS4+yX9/wL2/UT7pANxAYAALQkf/9f09QABAzX2Gf3xBOr5PP05Be//8v5f/l/6hf6ZAFv6HfzaA6j9gfuLBKT6efp2COj8mPrgCNQCIfx7BWUG+AK1AsH7Mf9KBQP+0PzaBuECyvkVA5YBjfrSBqgCvffFAnYIef2z/nMGYP2I+P38vP56AkID7f44/3cCH/4L/74EOvs2+jIG//wb+7oIzwDE+bgDrQCj+Sv+6f48/1kD7v6f+00CmAH++RsBwQJN/R8H4gHx9WAE0wRD+PP+cAQK+2r7iQUvBLv+uf4j/bL9+AD8/Ar8EAQ0/zD52v4H/Nb+DgjB/XH98gjGAe78rQW2A03/kwLbAev+cwReBhT+UgMGCWD85gDRBDT8gAVMBDP4HQImBKf7I/9jATT9m/rv/LD+tv2KAhP/YPtBA87+UvvaBOD/c/z/Aob8Hf16BT/7wPj+AKj9rPqn/3UBnP3R/3kBRvra/5sFgfun/YwFOf6TAm4EofqyA8cDZ/h+AB0Ep/5c/6AEAwVwAHMBvv+O/aQDzv//+rwD2AFm+YH9PPyv/zUG6vod/XcI2wAE/RgG3AMY+xEAvwJz/n4C0wcoAF/+LQbh/lX8WwOq/mIBhAEz+sEBCAJb+g4CvgMS+1b9kQBR/7j+iAEOAHD50AB8AGX30P98Ayj/mAC9+u380wUJ+lb5EgXg/oD76QIMA1P+awCzAn77W/y3BLT9cvugBBoAFf0xAK79fAPaAIH5eAVpBsP+1gPDBbEBuwFcA2IB7v7/A1AC3froAqME6/tx/gr+lv9/A//52/1ICT7/U/zXBLcBGfmE/C0BrfyJ/zIFNv9K/bEDDQBb/aoBLgBJAfL9JfwaBmwBIvkJA4YEW/ki/MQDKADeAMMCgv3T+Lr/qAEM+bD98AJjAZYALPth/8EFJvzQ+1EGy/0G+e0DQAS0/sUAVAIN/mf9KgMWAGb+ZQRmAFf7Mfzd/vQGsQEB+mAH3AXU+V4DOQa7/Kj/NATp/+L+OAR7BOz8tQJ8Bgf+DQC7AaMC5AMJ+sv+1Qdg+nD5kgMM/VL5i/4V/zX8Ov0cAT3+gP3GAwz/U/1jAloA9AFP/aD7awhbADH1WQN4A3z4Pf8OBmYAJQC5BFn/NfmNANwEbvxS/5YC2ACNAXP9cQNwBKT47P2DB7X8o/uJB8gD0v4WAo0Al/3PAEAFhwCZ/2YE3f/N+8j7k/+mBrP/4vlhBvYDx/dXBTMIZPpp/RcDo/2y/HkDDgXA/qv/mwSl/uj+nQReBQECxfjB/loF3fcu+60HtfoZ+egDUP5j+8v//P98/Pn6jgGS/ZL4RQGmARf/6Psq+1kGVf9F9poGIAVB+MoDdgZa/jEAZgTRA/T8if8eBjz+2v67A0z/+v5//loF/AQ896wBVgvr+1f+RAl//o77xAJ4AZT8Yv8GBxQANvqnAvr/R/vK/LoAhARZ+5/72Ah4AbP3XQThAlL27/v5AMD9P/z7AaQDO/2y/XgBav6p/dEDlwau/y75LwMIBkj45P3dBwr5WffjBYIB6PveAtgDxPtV+Of/RQGr+cf/IwWO/hP6xP9cBzT+SvrqB2IDQfbmA0gGAfurANACFQBG/qv/1gXuALD+jwWhAD37Vf+FBZYDlfmYArQKs/oD/fMJePyL+t8DhAC8/E38lgSkAwX69AHCBVD9G/9dBBgEEPuM+ykJAP+N9U4EzQCL9SMA0gDP+6n8Bv65AGT7pP0fBMf+LP1FAyIFRv7h+V4EawVG9wH/dAdB+yH9YwcBA23+/f+uA3v/8/giAFIEXv7o//kFQwFt+t0AkgeY+035qgfeAlX61wRDBzH8/v7pAeT8kPt7AEwHkQJ1/lQEEwPy+ZX9Cwc5AOb4eAMvCJr80P74CD7/k/vZAmj/WP03/b4BkATx+yn+VAXb/nH9iAaNApj40fulBej+1vZxA4ED8fgYAa4Ccfvu/e3/oAEN/VP7gwSkAC36EgFyAyj7jPnnA8UEHvmTAJYJoP1B/2cHAQCx/6oANQFxBPX9WwBnBZX+2P70A5L/4fneAH0Govyh+iII5wOu/LoEzwI5/JX+kABKAHH8xf1QB7cCIfzfAU4Ctvq6+hcFtgDK96wD0who/L7+sgR+/Cb7AwBZ/iD/Ef8xAVIDV/zG/DYCdv43+2EFUwXm9mr9Iggr/wH6GgOMAMH5oP8+Aej9rf2h/1wDn/5++f4ALwFD+Zb9dAIp+Vr5CQeRBbf7zwF+BxD9xv0iBZ3/Gf9SAxQCPwO5AFYBswU+/9v9GQTY/yX5PgNwCIH8oPzsBY7/Evq6Asj+b/mo/zj/XwDH/pP6HAJoAbH5sv8aAoP7Rf7pBaP/9PjNASwEWvoF/ccAVPrb/VABOf4cAAL/6/8NAuL7Qv32An7+OvwSBBEGzvmm/YkIW/5A+uAD6v9e/O4DhwK5AQwC9/2UAy8C0/uVAUADlPzb/jYDWvqI+bkHtQNw+j8CkASX/PgAjgRv/+b/jQClATECgf4XAtEGfwDZ/TsEVgGd+psCeAcO+1n8eAW9/gr8kAQkANP6gQCF/9D/CALx/XQB1gEI+4D+/wFf+8T+ewdo/ur4PQPMAZX66/9SARb6ZABlA3P+eAENAEkADQQ0/lf9LQO1/nb7HQJ/AZf6eP9GB6z/KP3nBCYBJ/6IBMIA6P8kBID/bwLrBGH+lADaAqP9kf7hArb8FfslBuQCdPpvA/IEgvxwAcwCJPun/qf+w/5kA3r9jP6pBegA2ft+AVIBv/sDAlkFM/y6/fkF9P+D/d0C4v06+0IAPP9q/6wBGAC4AUkBcPuv/CsBL/yf/DoFOP/F+QcFMgQS+xUAFQEw+Uv+0QLJ/c4ABQEw/2sD3P+0/GgCRgHi++UAZP+A+UwBzgbB/yX/0AT//9/9YgOj/gr9xwIXAQUBIANT/xMAxgI0/9P+PgLD/xr/XAW2Agf7gAHaAoP6w/5DAQP6A/4dALz86QCa/qv7hAJxAmf8pP45Afz8QQF9BD/9TP7xA9v95/y0AWf82vwzA4EAxf/CAHb/0wFhAvb8gvwzAWr/6f2wA/QAqftGA6sEM/xT/1UB9fx7ABIEfAAjAQ4C0P/fASAB+PyBAPQC7/1ZAKIBTPqdAC0Ggf3y/GADZf/C/kMFBgGK/OcA6gCUAAACN/+u/2MDMQBQ/4QC+QAzAqUFTAH++nL+awBD+7H/NwKQ/Cj/wwGE/bP+iv6D+y7/MgEi/VP9tgDJ/tP/tQNb/T78lwIu/sP9ngRq/xH+awQSAiEAygBG/1sBZAM9/2b9qwE+AYz/PgNyAJv61gCjAz7+3wHWAi7/2wLWA48Az/9bAFIAVQFHAar+M/85AtH///6yAVL7Yv3OBRn+BvwPA/L/lf6/A0gBBvs8/Lj/uv/+/yj/lf6rApABPv7FAcX/xv6gBfcA9/ouAJkBtv0QAa4CVfxe/a0Cif+6/fL/1v79/0gBSv6u/Vn/mv5W/yQCEv5U/coDIgED/nkD4/9s+yYBXgGm/h8AMAA4AaEC3ADa/lsBoAGK/joBaABh+0UCogUB/+4BLgPb+6D/NAPP/mn+JAERAoUBeQEVAQgARwCB/2X+EwFb/0D/xAaPAPn7uAFz/XP7IgFA/6L7AP2H/3EAHf+g/qD9SP6pAMP89P7TAQv+ogRsBOP63/8+AeH7Tf+7AXH98/2xA2cDy/0x/mcAdv8EAAj+Sf0KAWz/LACzAxv+Nf1AA5X/IfxwADUAL/1WAgoEcf8u/2oApP/F/kj/Tv+qAUQE5ADXAXQBdfyFAQEEffz5/sMDbf48AO0FfACZ/HX/kAHe/jf++wBMAb8BXgDy/r8BHgEMAO0Cgv2X+dwAP//x/AIEYAEz/Gb/sP90/V79X//C/5H+5QAP/139cgFX/d79bQEL+yP/3wNO/tYBWwSY/jL/7wHcAYf/D/5AArcCQAIoAdT9PwK7AJH8vgGZ/q78+QRXAvT+WgODAD79cAEpAk3+o/4bAvMBxf4e/yj/9//lAlX/2v8aApv9mAFKBK386f4hAwr+X//AA/j+evzs/kcBAQBp/UT/Uf/rANL/x/zkAQsCrQDpAqb92/rlAS8A4PxTAwQBTfvxAE8Dq/7S/MP/CQFu/xAAWP/o/vYAwf2N++/9u/ynAFcFWP+QAXYEG/2I//4C/P59ABIBiAEIA40ClgIYAJ4ChQMB/d3/SQFH//AEFQOt/8AEif83+80Adv///Ov+CAFXAjz/L/5B/0j/hwB8/VP9UAI1AGQBdQOz/fX+ewCe+nP+7wFw/IH+BAFh/2kA9v6T/gf+mP5m/zb8JADpAl4AOAJP/079dQFw/pT8FwLr/sj89wLRA1kCwP+b/tYAnADa/zT+/v+ZAij/MP0R/v79aAADAlr+TgBkAgv94gCaBGP+w/9DAk8APAF4AKn/pwAsAtYC7P/r/5MBfwC2AcX/r/3+AjQAMP1oAzMA0f1wAYj/eAHOAFv95P8GAX0Ai/7O/VEBkQHi/yP/m/wd/74Azvq6/2cDTfyD/08D3f4Y/47/Yv9k//T9Zv///vf/DAKO/or9uf1k/i4CO//T/vgEBP8y/VsEYQGMAcEDNf97AN8BYgG6AH4AYQOzAMP9Of/D/5YB9gDW/nICaAL3/EAB2wOO/jf/8gBSAMoAsf8X/7D/rAHLAVD/uv9vANv/9f/X/iP/6QEo/6b9iQN+/3H8xwHe/gf/mQE+/kH/vAEzAe7+0/00/zoAqv8h/tr9mQA9AdD8c/+rASz7mP6kAtT/p/+K/rD/tQEFANf/wv9t/yAB4/5G/Jz+PwFmA7QAav9+BAz/EvwFBGAAZP35AhgBYgDWAaUAmwBu/5IBEQH4/dMACQOxA1QBzf1YAcYAPfsFAc8CLP38/zkAEP/LACv+pv7B/rb+1wAL/sv+tgECAQf/0vwO/8kASvyR/AcD+/5Y/BMCfADH/TD/pv/k/kb/iQH4/v/8UwD0AMb/P/7k/ksB4f7T/KcBlwG4+6MA6QKv/t//oP/5/iIBXwEjAEH//P+QARgA+vyU/m8CkwHB/n8AUANz/xr+8gOKAN37IwDZAZkA1ABwAHX///77AbICOf9OAY0E0QK3/ov9+wDp/9P7VQEHA1P7rP9bAo79YP///vX9Nf9H//T/6v3g/XQBSQE+/Yf7lv8hAaH8Pf6UA5H+Vv2JAy8BR//J/24AHQFi/9YBggEc/mMBrgKx/m79sgB9A4r/KP4SBZADYv1VA5MEa/5eAMMCVAHHAIECpQFG/4kB5wIcALT9jf6uAksBOv3zAlYEwf38//kDFP9S/ZgARAF3ALX/AQBH/5f+SQE8Amf/gv8mBCUDW/yE/ngDZv6a/BcCUwFG+xT/SgNT/vf8sP9z/9z+ngGAAcD9Of1CAHEBo/xj/GMD3AFW/I4A0gJ5/NP9/wOP/+L9owBKALYApwAOAU4Br/8bAHkCrv6c+50CZwUi/0f/IAXsAM38qAJuAvT8P/9RArwBGwAwAUACyv43/5gCnADD/UABGAWJACr8hgKRAhb6C/+GA+j82P2DAr7/bv4k/zz/nP7H/Yr/1P8X/oT+UQNKA9r7X/4OAyn7dPteA7f/vfx1AQ8CTv/8/eX+xQC6/u//YgK6/hv9QQBWAvH8WvwGBLEAe/peAe4C0fs9/yoE9v66/DQA8wB1/8D/8wB4/zz/0wDNAr0ALPzvAVgEiPyY/ikFPv/0/YcERwE3/RgAggEHAQEA4f+HAfb/NP6PAVMCtf6SAdkFrv5X+i8BMgGr+tn/YQM4/aP9DgKs//D8gP4wAJf//v0gAPgA/P3h/UgBXwCM+ib+wwIU/GP8owQWAJ/8HQKYAN/97v8BAAIBWgBB/3wCtgGK/oEAVQI5/Xf8ygN5AfL8RQOPBGD92v/fAgT/Sv4LANwBCgFk/4IBVwES/tv/OwPjAGb9RQFQAxb9Qv9XBYP/bf2+A5QA+vw9AFQBdgADAKn/lgAeAB7+IgBwAfb9fv+8BO3/7/tUAlMBKPxRAK4BTf15/v8AdQDt/h/+DADhADn+I/8iAnX+RvxHAKD/9vqg/+sD9v2u/fYCCQD+/BEBNwF+/rT/DAFTAWoAMv8fAbEBtv5KABkD+/5b/rUEJgLw/e0CTgPr/QQA/wE8/7z/TwDwAFMBPP8bAPgBzP6L/acCDwK8/ksCXwMo/YD+TQOL/r78iwGvAJf+1P/AAEEA5P7B/rf/Wf8A/gcAvQEZ/k/+MwOpAMH8GAKnAKD7JgCZAfj9Ov8dAaQACAD9/mD/ygC7/1D/8wHMAPr8AwDeALT7pP45A/T9Tv7TAmcA5f4fAU8BmP8U/0gAnQFpAUcAxQByASD/Z/9ZA00A9v1AA5UBEf3AAWYCP/4BAC4CjP85/6AApwC5AL7/H/+KAEAAx/1bAB0CRP7SALgC/Pws/ewBh/7X/NgA6v+J/joASADU/yX/j/7+/rL/bP6j/lEBlv5y/JwA7//W/D4BtgFz/B4AjAIJ/6z/UwFuABgAWwBuACQBWQErAE0BGgLn/hoAtAJF/tP+dgOD/+n++ANIAVX/1QEqAY3/3/93ANkAkgHtALz/xwCd/3L+ugIKAkD+AQKWASP9/wAlAvr9kv+sAWj/2v7OAK0APQARALn+Tf/2AGH/JwBtAn3+a/+dAvL9aP2RAVz/lf1CAUYAsP06AIgAz/4g/0X/8P41AOL/dv79ALv/rvzA/17/OP0OAaACIf4RAAkDG/+l/8gBtv9s/8UAewCCAFEB5P9HAIcBbP8EAGYCnP8r/+oChgDo/tIDeQEJ/gQBTQBm/j8A6gAzAGoALgAf/5n/Lf/3/X4AdQH5/lwBxAGe/SkA3QGv/Cj+IgHl/kj/TgFnAF7/gv/D/kT+yf8UADMAlgEh/1X+dQG8/uL9WAHh/vL8LQGaAA3+iwDEAIv+tf4+/1L/LgAtARQAswCTADX+u/+c/8T92QAQArn++//hAg3/PP/KAZj/Jv/EANIAPADJAIIA1/9IAGn/BACnAbgAXAABAuv/Bf68AXQAF/2/AJQAU/5XAKsAdf+U/1f/B/8n/z3/Ff9U/6z/2v6J/+D/+fyq/t0Awfzj/WsBjf4l//MAL/8U/4P/4v/N/yv//P/u/8T/c/+6/kwAoP/K/p4Baf88/eoBbwEN/9EB9QA8//f/jv+w/8b/gADtAOT/dQAKADIAiAB0/hYANgFw/q0AXgOc/97/tAHj/ir/fwCsAMoAIQCWABMAkf/p/xcAPQHRAIcAswGb/73+HgKnAMn9EAFOADL+dAApAB7/pv+h/3D/Jf+e/0EAEADx/2//v//8/zv+9/+pAWf+IP8PAhn/Ov8tASz/dv+p/4f/uQANAF4AwAD9/+P/s/8cALX/6f+sAiYB6v6aAvgBnv6zAbAA+P5iAdoAngCaAH8AhQFYABIA8ACcAMMA6/+OALEB8v5QAKcC/v4K/+wAUf6H/54Aj//yAOT/t/8/APb+nP+7/+f/uf+A/y4Blv9o/qgB/v8N/RsAr//w/TwBugBe/7b/jf9oAFH/Sv+kAGgAKQCw/1UAqQBI/6UAWAEs/gD/PwFD/xgAgAFl/wEAKAAj/1YAJABEANUATgDH/+H/2gDu//7/6wEzAJb+eAF6AeH+bwFoAez+xADKAJYAdgCm/74AXQCB/1oAUgHrAHcA1AAqAAj+4f78AJz+3v4NAbD+wP/cAGD+cv/F/7n+l//w/iH/GADL/17/F//E/7L+nf1iAP7/jP1SAMkAr/43AaIAKv/V/83+KwDg/+L+tACtANv/k//w/8n/pf7q/xgBnP6v/wUC5v/8ANoBhv6j/6gAnv8WALj/YgDcAPz/yf/G/5gA/f9g//AA4v/n/rABcgGT//kATgDF/i0AIACnALAAkf+0AEwARP+s/9gA4gAHAAIBagDr/k4AVQH//mf/xACB/q7/oQGk/2T/yv+w/9n/Xv+3/6gAkwDJ/2z/Zf/2/mz/LwGfAAL/qgC6AF7/8wB/ALb/3gDc/2UA7wDK/80ADgE2AAoAWQA1ABoAeQHlAe7/bwAhAqn/SQC3AbP+av/rAD8AUgDF/6UACQHc/xAAKQAeAIUAewDaAOj/+f7fACwA+v51ACT/4f7jALX/nP8lAIj/OwCu/2T/wf/Z/3QA5/9WAF0AHP9wAOQAnf6S/4kAhf7v/3YB9f8g/xr/GQDL/w3/AgAPABsA4/8k/+P+r/7D/88Atv+a//cA9f8iAKwBNwBP/5QAhwArAFIAXgBMACcAJgCG/3v//f9ZADEBbQAo/wsAyABa/xwAYgF8/1H/ZwBXAAIAaP/v/x8Ao//T/8P/p/9mAPkAvP9W/nX+c//B/rv+iwDh/pb+swB4/1z+Mv9R/0H///4+/5D/M//4//7/DP+t/mf+g//i/6v+w/+IAEb/iAAIAez/6/9R////JwBS/zAAQgBvAN8AMQB5/wT/5P+JAFv/KwCyAc7/cwAiAr3/7P4IAJ8APgDC/6gAygBeAKUAsv8b/+r/egDjANL/WP/oAHcA6v8SAVUAQ/+3/wQAcgB7ANz//f9FAGgAHQDw/1UAfwDRANL/of4uAJgA0P6B/7QAyv6w/pAAUgAO///+xP/1/+L/jP9K/zH/1/9BABH/WP6F/xABYQA6AGABRgAr/1cAUgCy/7sAnAAzAMcAKQANAHgAqwDhAEIAqf9bAP4B5wElALgATQFS/xAAFQJYAIb/NQCCANwAVwBHAK4ALgAiAC8Af/9AAFsBKQGQ/4//QAGZ/x3/ywAu/xL+9/86ALH/2v8r/0L/vv/1/xgAw/8DAEAAdgCn/wr/xwA/APP9bv+MANH+ef/WAFMAkP/s/nD/LAAvAKv/nP/0/ysAywDW/7L+GgAEAfv+w/8gAiIAXP9DAeMAkf8mALkAXACzAFEA3/+eALIAnABIAEv/LADbAX4AEv/gAIAAUP6w/1UBGwCI//r/o/+0/97/Y/9EAKUA0v8JAFH/Qf8XAVAA8/25/lQAGv5+/n0BNwBz/rf/HwAZ/5j/vP+H/zEAYP9T/6n/W/9fAHMAbv4b/nsA1f8c/tIALwHS/mv/4AAZALv/CgB2/wEACgCM/2cAVwAeAIcAZP8B/jQARAGi/tf/UgLN/wj/dgE8AUv/p/8sADQA2ACeAKoA3ADr/9j/GQA7/40AsgJOAMn+eQGhACz+TgA1AfD+X/6b/57/6v8sAG7/pv87/8z+4//0/6z/SgEwAPb8Hf8dAZn+D/+nAcT/zP2y/7AAKAA2AKv/bv+k/2P/BQDUAM7/GgChAP79of4oAgEB6f6eAbIBs/4yAPMB8QAkAFoAFgBzALEAXgBMAaQAIAAuAUYACv+oAWsC2/7q/3MCpf8H/9MBKAE3/7D/FAAkAIAAJwB2AJ0AqP8fAIYAIP/1/xICh/8W/pkBIwE4/rAAVQF2/n7+BgAtABkAEgB6/9b/av9k/6MA6P91/9AAVwBv/df/WALk/vr+lAFg/9v9TgDvAMP/z/9X/6n/EQC4/34ATwAz/6D/XwCs/uP+wgI/AZv+TAFcARr+0f/dAS4A3v9qAE0AvABdAFYA1gAVABEAAwFbAEv/pgGvAtv+Z//UAQD/Lf6rAdkA+f4vADoA+P/9/7D/bwBWALX/IQDm/9L+sP+aAWb/Y/10ABYAWf0LALUBsf43/6sAtf+3/7D/6/9QAJH/kv8BAG7/pP8qAZwAEv6D/8cB9P7d/igCMwBx/gQBtwCK/+z/AQBPACMAnv8iAAQAcP9zAH0A5/7m/p4B5gBU/iwBqQGV/vX/pgGE/1P/YQAaAGgA8f8SAIwAuv8aAJMApP81/+MAmQHH/gj/hgFJ/z3+MgFJAGz+EgAmAJj/rP88/8j/nv83/yIAuP8c/xMAxQBe/+n9hgC/AC7+OACQAer+Sf8WAa//rP/m/83/igCe/xcAPABb/xAAvgBPAOr+/f+yAZ3/Kf/KAXAAj/4sAZgAPf9AABAAgwA4ANL/YADV/+n/6QCgALv/5P9RAfkAxv6sAIEBnP60/yYB1P4H/yMAwv8gALP/6/8lAJH/XQBQAJT/kv9cAMcACv8r/4oB/v/M/iQBAABA/kcASQCw/87/fv/K/5v/z/9AALz/YP/b/xYAVf/C/p8ARwG9/tn/8wCx/pL/ewEBALD/NwDW/0oAPABiAG8AsP8CACsAyv9//0sAuAEoAAL/JgE1ALr+LQHmAPf+agBbAPP/dAD5/0cA7f+2/zoA0P/I/woArABRAC/+A/94ADz+V/9kAej+C/+BADf/mv/K/3L/tf8r/6//2v+x/0MAGgAmAOP+Mf6aAP7/q/5dAXoAcv6vAKUAn/+XADIAHQAEAPL/UgDx/2IASQALAA8AA/9eAHwBRP80ANwBYf8NAPcBKAAPAN0ASQBIAFUAWAAnADIAQgC//+X/kP+z/2wBbwBA/1cBcQCx/uwA9QAs/3cAsQB//+D/5P/F/wwAIgDK/7T/CQDf/7oA0wD2/mz/mgCS/hr/cwF2/wX/ygBo//n+3P9Z/3b/sv9P/2//q/+v/4//yv8R/3j+bwBRAND+KQEPAbb+hwAEAR7/RACCAPX/jAAXABQALQBKAEIAHgBqAJn/VABuAaT///8PAqL/Ov9JAVj/Av+yADEAPABJANf/8P8HACEA5f8qACcApv/kADQA3/72AHUARv5RAH0Anv72/68ApP/1//H/uv/n/wgABwAmALoAGQBRAKkA8v7k/xYBO/9m/0ABnP8z/0oBrgDS/0wA7P+r/ywAQQAdAJQABQCL/y0Anv+i/0MBeQAO/30ArwAj/8AAwQHY//D/pADY/2kAwQBZAJoASgC8/yQAVwDz/8YA0AA5/4L/swCX/zz/WQEqAOj+fQAOALD/XAD0//f/JAC+/9L/KwD1/y8AhQCO/9b+9f/r/5/+KACOAH7+h/9yAGf/0f/x/2r/jf9V/2b/1f8HAAkAAgCW/4r+Y/9XAFL/0/8LAZX/Kf/RACMAlf88AOn/2f/1/xkAGgAgAAIAqP/j/1T/jv/SAPr/kP/AADYAJv9vAJIAXP+v/ywA7P/s/zEA5f/Z/w8A2/8mABcAz//UAJwAXv9eAGcAL/+t/0kAa/8F//T/2f83/5L/hP9a/7j/k/9Y/8D/Xv/N/1oA/v51/1AAQ/9I/zcA6//1/tf/NwBZ/57/3/9y/6j/zv+G/+z/mf9i/y4Adv9C/5gAVgCx/5gAswCy/+//5AAYAKT/SQDl/xIAgwAiAB8ABADH/w0ABgB8/ykAzADB/8n/vgDJ/y7/fwD3/8f+y//y/8L/PADK/5L/uv+H/7f/HwC3/2v/HwDB//z+VQBSAOT+2/8TAM7+uv9zAOX/9/+i/3X/uv/j/y4ACAD+/wkAYAD3AML/z//7AGn/c//FAO7/nP/MAKQA9v9OAEYAPQBZAGMALACSALcA6v+0AFUAvP9oAeQAmv8GAdUAvP/ZADIBRwA4AHcAOwBcAOcAtACeAGUA8f+iAPEAQwDeAEQB6f/m/8wA/v+k/5QAVgA6/+j/LwDJ/1QAAACH//T/9//E/0AAIgDA/6UAMQBX/18AZAAE//T/tgA6/9z/+gAoAHcAbwDQ/zMA9v/s/3oANADv/2EAtQCv/6T/vQAXAP3/8wBLANP/0QD1AFwAdwBFADUAbQCGAFwAbQDJAGEASAD6/1//sAAAAZ3/bwAGAbH/XQAcAfH/z/9TABcANwA/AAgAYwBhAJP/6/9wAMj/TwCtAIz/f/8/ANf/q/9iAB0AnP/L/+T/mv/V/+3/z/+6/6H/sv93/6X/mP8rAAgAx/6R/+r/FP9c/2EAjv8z/xUAbv93/7//mv/6/+//a/+8/1AAqP+0/wkAUf+s/38A0/+4/4YA4f+V/wgAx/+y/8r/3f/x/83/7P8RAOf/qv+9/xMAv/9o/wsAWACt/9b/YQCV/0r/yf9y/zP/qv+o/77/z/9Q/3v/3v+T/3b/FACx/77/WAA5/4L/QgCR/1j/yv94/z//8P/l//P/4f9q/7T/i/9J/7//BQCz/47/GwAsAKz///8aAL3/4P8aABYAJABLAEIAHwARAA8AMACKAE0ACgCbAHkAXAB9AK7/AADnAFIAWAD3AIgAWADUAE8AIABtAEIApwCUABkAXgDFADUAzf9tAEEAPAC1AEkAGgAvAOH/3P/x/8j/0f8lABgAwf/5//b/0v/Z/7L/wf+f/7L/qP/F/zAAkP9p/+//d/90//v/jv+i/x4Auf/1/zEAev+8/wkAff+O/xcAOgDw/y0A+//S/2QA6f/4/4AA+P/K/5YACgDG/28A8/8qABwAAABQACAATAD//xEAIAB9/7z/KwD+/1YAXwDs/1YAcAD4/zcAcgAHACYAmAAsABUAnQCBAPv/NgAhADEAtQDr/9v/ZwCY/8L/agDj/8X/ewBAAKf/5f+0/43/EAC+/7b/IADx/4//nf+k/6T/CQDW/63/EQAyALL/+v9sAHH/+v92ANr/8f8aAAcAtv+v/6P/vf8DALT/tv8mAMv/0P+oAP7/pP+fAAwAff8/AMH/tf9ZAOr/8f8PAPD/0f/Q/xoA6f8vACcAo/8yANj/J/8bACwARP+2/wcAbv+d//n/2f/E/7z/x//D/+v/2v8CAIUA4v+2/yoAff+L/z8Ajv9W/1sANwDz/24ACACZ/+T/1P+u/xEASAAWABcArP+C/0gAHgDB/24AawCq/zIAtgCt//f/hQADABcAAAAEAGcAYABBADsAUwAGAAAAXAD2/xsAtAAOAL//jgAvAML/qwAsALL/LwAdACMAOwAgACQAIAAJAB0AYQBCAL//NAAmADr/EQBxAKf/+P9eAKz/wf/9/9j/HwDx/+T/AAAKAPP/8P8+APf/AAA3AJ3/nv+FACIAyf+TACgAnP9DACYABAAlAP3/IwDp/93/AQA2ACoAwP8cAP//ov9JAJYAx/8JAHcAqf/b/0IAAAAkAA8A6P8VAA8AHAAtABsAAADc/xoA2P/x/48A7/+n/2cAHQC1/10AQgDN//L/4v8AAPr/2v8CAAIA8P/l/yMALgDl/z0AQgCz/xEAbQC4/9n/UgDe//b/KAD+/xQA7f/w//3/8f8DAPL/8f/A/8r/HgDK/7r/XgATAI//LQAZAKT/JwA2ABoACwDN/wAAAgD8/xEADQAIANb/5v/s/63/HQBfALD/0/89AMX/5/9KAPT/1//E/8H/5v/P/wUABgDw/+X/xv/3/9v/7P9LAN7/Zv/5/+r/k/8dABwAwP+//7f/0//m/+j/BADo/9r/zP/a/wkA8/8pAAoAev+0/xwAwP/o/1wA7v/I/+7/5v8EAAIAHwAWAOf/5v/g/wAADQASADIA4/+9/zUAHwDM/0MANAC5/9//7//j////BgAUAPb/4f/v//f/KwA1AEIAKADR/wUAMgDZ/wAAYgDq/9H/FQD2//z/CwATAAQA3P/k//P/CAAlABEAAQDT/8b/HQD+/9z/PQAnAMD/BwAfAPD/EgAWAA4A9v/z/xEAEwAoABcA///z/+P/EwAoAOj/DwBFAOX/4P8rAP7/9f8dABAAAQD1/wEACwAHABQA/f/y/+r/5/8GAOr/6P82ABkA1v8TABcA4P8IABcA/f/z//b/AAD8/wQABgD5/wAAAAAIAAoA8P8TACQA3//n/xwA7//u/xkA/f/q//L//f8AAP//BgD+//z/CAADAAsAAgABAB0A+//f/w8AEADp/wsADwDv//z/CAANAAcACgAIAAAABQADAP//AQD+/woADgDv/wMAGwD7//n/EQD9//b/CwAIAAIA//8BAP7///8GAAAAAgABAAEABwD9//n/DwAGAPH/AQABAPP/AAAGAP3/+f/6//n/+v///wAA+//9//v//P/8//n/AAAEAPj/+P8AAPr//P8DAAAA/f/+//7//f/+/wAA/////wAA/////wAAAAAAAAAAAAAAAA==",
                off = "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OwAkAA8ASwARAIv/xf8lAOX/EABsACkA3//R/9X/0f/k/xYAIQASABQA+P/S/9n/1P8LAFoAFgDl/ykACgC2/wAAPQALABAAJAADANv/3v8AAA8AMQBLABwA6P/H/7P/6P8ZAP//MgBsAAoAzf8DAPL/3v8mAEkAKgAAAO7/3P/R//j/DgALABQAEgADAAMA5//S/xYAKgDp//X/EQDY/8r//v/+//L/AgAHAPH/2f/k/+L/5f8QABoAEgAFANf/y//1/+r/3f8lACgA7f/z//L/0v/U//7/EwASABEA///g/93/+P8EAA0AEwABAAMA/P/Q/+D/GQAYAAsAHwAFANv/5P/4/wAACgAVABEA+P/y//H/5P/3/wkACwAXAAEA4f/1/wMA9f8HACMADwD6/wEA+f/v//v/AwACAAIABQD7//H/+f8BAAkADAAAAPr/BwD8/+n/+//+//T/AAAHAAAA9f/4//3//P8CAAUAAAD+////+v/1//r//P8FAAwA/f/3/wAA/P/4/wUACgACAAIAAQD9//7/AQADAAEAAgACAP7//v///wAABgAFAP//AAAAAPz///8DAAIAAQABAAEAAAD/////AAAAAAEAAAAAAAAAAAAAAAAAAAA="}
            local sounds = {}
            local function load(key)
                if sounds[key] and sounds[key].Parent then return sounds[key] end
                local ok, id = pcall(function()
                    local make = getcustomasset or getsynasset
                    local path = "YDI_nv_" .. key .. "_v5.wav"
                    if not isfile(path) then
                        local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                        local out, acc, bits = {}, 0, 0
                        for c in CLIPS[key]:gmatch("[%w%+/]") do
                            acc, bits = acc * 64 + abc:find(c, 1, true) - 1, bits + 6
                            if bits >= 8 then
                                bits = bits - 8
                                out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                                acc = acc % (2 ^ bits)
                            end
                        end
                        writefile(path, table.concat(out))
                    end
                    return make(path)
                end)
                local s = Instance.new("Sound")
                s.Name, s.SoundId, s.Volume = "YDI_NV_" .. key, ok and id or "rbxasset://sounds/clickfast.wav", 2
                s.Parent = game:GetService("SoundService")
                sounds[key] = s
                return s
            end
            local function sfx(key)
                local vol = math.clamp(tonumber(Config.NVVol) or 100, 0, 500) / 100
                if vol <= 0 then return end
                pcall(function()
                    local snd = load(key == "off" and "off" or "on")
                    snd.Volume = math.clamp(2 * vol, 0, 10)
                    game:GetService("SoundService"):PlayLocalSound(snd)
                end)
            end
            task.spawn(function() pcall(load, "on"); pcall(load, "off") end)
            local function flash() -- chớp tối màn hình khi kính che mắt / bật tắt
                if overlay then overlay:Destroy() end
                overlay = Instance.new("ScreenGui")
                overlay.Name, overlay.IgnoreGuiInset, overlay.ResetOnSpawn, overlay.DisplayOrder = "YDI_NVFade", true, false, -5
                local f = Instance.new("Frame")
                f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Active = UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 0, false
                f.Parent = overlay
                overlay.Parent = gui.Parent
                TweenService:Create(f, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
                game:GetService("Debris"):AddItem(overlay, 0.5)
            end

            local function stopAnim()
                if animConn then animConn:Disconnect() animConn = nil end
                for _, j in ipairs(joints or {}) do
                    if j.Parent then j.Transform = CFrame.new() end
                end
                joints, anim = nil, nil
                if ghost then ghost:Destroy() ghost = nil end
            end
            local function play(name, duration, step, done)
                stopAnim()
                anim = name
                local start = os.clock()
                animConn = RunService.Stepped:Connect(function()
                    local t = math.min(1, (os.clock() - start) / duration)
                    step(t)
                    if t >= 1 then
                        stopAnim()
                        if done then done() end
                    end
                end)
            end
            local function ease(a, b, t)
                local k = math.clamp((t - a) / (b - a), 0, 1)
                return k * k * k * (k * (k * 6 - 15) + 10)
            end
            local function joint(a, b)
                for _, d in ipairs(plr.Character and plr.Character:GetDescendants() or {}) do
                    if (d.Name == a or d.Name == b) and (d:IsA("Motor6D") or d.ClassName == "AnimationConstraint") then return d end
                end
            end
            -- giơ tay lên ngang mặt; e = 0..1, both = dùng cả 2 tay
            local function armPose(both)
                local right = joint("RightShoulder", "Right Shoulder")
                local left = both and joint("LeftShoulder", "Left Shoulder") or nil
                local elbowR = joint("RightElbow", "RightElbow")
                local elbowL = both and joint("LeftElbow", "LeftElbow") or nil
                local list = {}
                for _, e in ipairs({{right, 115, -28}, {left, 115, 28}, {elbowR, 55, 0}, {elbowL, 55, 0}}) do
                    if e[1] then list[#list + 1] = e end
                end
                return function(amount)
                    joints = joints or {}
                    for i, e in ipairs(list) do
                        local j = e[1]
                        joints[i] = j
                        local c = j:IsA("Motor6D") and j.C0 or j.Attachment0.CFrame
                        local r = c - c.Position
                        local goal = r:Inverse() * CFrame.Angles(math.rad(e[2]), 0, math.rad(e[3])) * r
                        j.Transform = j.Transform:Lerp(goal, amount)
                    end
                end
            end

            local function firstPerson()
                local head = plr.Character and plr.Character:FindFirstChild("Head")
                return head and (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.5
            end
            -- góc nhìn 1: vẽ cây kính riêng trước camera để thấy động tác; k = 0 ở dưới màn hình, 1 = áp vào mắt
            local function ghostAt(k)
                if not ghost then
                    ghost = Instance.new("Model")
                    local _, info = G.build(ghost)
                    ghost:SetAttribute("YDIGhost", true)
                    for _, q in ipairs(ghost:GetChildren()) do
                        local w = q:FindFirstChildOfClass("Weld")
                        if w then w:Destroy() end
                        q.Anchored = true
                    end
                    ghost.Parent = workspace.CurrentCamera
                    G.ghostInfo = info
                end
                local plate = Vector3.new(0.25, -1.3, -2.2):Lerp(Vector3.new(0, 0, -0.55), k)
                local base = workspace.CurrentCamera.CFrame * CFrame.new(plate - Vector3.new(0, 0.18, -0.66))
                for q, e in pairs(G.ghostInfo) do q.CFrame = base * flipped(e, 1) end
            end

            local function removeWorn()
                if wornConn then wornConn:Disconnect() wornConn = nil end
                if worn then worn:Destroy() worn = nil end
                wornInfo, NV.worn = nil, false
            end

            local function handC0(head) -- vị trí bàn tay phải, tính theo đầu
                local char = head.Parent
                local arm = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
                if not arm then return CFrame.new(0.9, -1.2, -0.8) end
                local pos = arm.Name == "Right Arm" and arm.CFrame * Vector3.new(0, -1, -0.1) or arm.Position
                return CFrame.new(head.CFrame:PointToObjectSpace(pos) - Vector3.new(0, 0.18, -0.66) * wornScale)
            end

            local function makeWorn()
                removeWorn()
                local char = plr.Character
                local head = char and char:FindFirstChild("Head")
                if not head then return end
                worn = Instance.new("Model")
                worn.Name = "YDI_Goggles"
                local handle
                wornScale = fitScale()
                handle, wornInfo = G.build(worn, nil, wornScale)
                local weld = Instance.new("Weld")
                weld.Part0, weld.Part1, weld.C0 = head, handle, handC0(head)
                weld.Parent = handle
                worn.Parent = char
                NV.worn = true
                setFlip(1)
                wornConn = RunService.RenderStepped:Connect(function(dt)
                    if not (worn and worn.Parent and head.Parent and plr.Character == char) then
                        stopAnim()
                        NV.stop() -- chết / hồi sinh thì tháo kính
                        removeWorn()
                        return
                    end
                    if not anim then
                        weld.C0 = headSpot() -- chỉnh vị trí trong Cài đặt là thấy ngay
                        local goal = NV.on and 0 or 1
                        if flip ~= goal then setFlip(goal) end
                    end
                    local hide = firstPerson() -- góc nhìn 1: ẩn kính trên đầu để không che màn hình
                    for q in pairs(wornInfo) do q.LocalTransparencyModifier = hide and 1 or 0 end
                end)
                return weld, head
            end

            -- bật / tắt: tay phải đưa lên gạt cụm kính xuống / lên
            local function setOn(on)
                if not NV.worn then return end
                local pose, from, goal, done = armPose(false), flip, on and 0 or 1, false
                play("switch", 0.7, function(t)
                    pose(ease(0, 0.4, t) * (1 - ease(0.6, 1, t)))
                    setFlip(from + (goal - from) * ease(0.3, 0.65, t))
                    if not done and t >= 0.45 then
                        done = true
                        sfx(on and "on" or "off")
                        if firstPerson() then flash() end
                        if on then NV.start() else NV.stop() end
                    end
                end)
            end
            function NV.toggle()
                if not NV.worn then
                    pcall(getgenv().Notify, {Title = "Kính nhìn đêm", Content = "Hãy cầm kính lên để đeo trước.", Duration = 3})
                elseif not anim then
                    setOn(not NV.on)
                end
            end

            local function syncWaist()
                local backpack = plr:FindFirstChildOfClass("Backpack")
                local show = not G.dead and Config.NightBtn == true and not getgenv().YDI_Blocked
                    and tool and backpack and tool.Parent == backpack
                    and not NV.worn and anim ~= "off" and not (anim == "stow" and worn)
                local scale = fitScale() * 0.5 * math.clamp(tonumber(Config.NVWaistSize) or 100, 50, 150) / 100
                local side = show and W.side("NVWaist") or nil
                W.set("nv", side, G.skinNow()[1] .. string.format("%.2f", scale),
                    side and W.goggles(side) or CFrame.new(), function(model) return (G.build(model, nil, scale)) end)
            end

            -- tay phải với ra ba lô (reach), rồi đưa lên mặt (lift); tay kia chỉ giơ lên đỡ
            local function waistPose()
                local s, main, other = 1, "Right", "Left"
                local list = {}
                local function add(j, waist, face, isMain)
                    if j then list[#list + 1] = {j, waist, face, isMain} end
                end
                add(joint(main .. "Shoulder", main .. " Shoulder"), {-55, 14 * s}, {115, -28 * s}, true)
                add(joint(main .. "Elbow", main .. "Elbow"), {25, 0}, {55, 0}, true)
                add(joint(other .. "Shoulder", other .. " Shoulder"), {0, 0}, {115, 28 * s}, false)
                add(joint(other .. "Elbow", other .. "Elbow"), {0, 0}, {55, 0}, false)
                return function(reach, lift)
                    joints = joints or {}
                    for i, e in ipairs(list) do
                        local j = e[1]
                        joints[i] = j
                        local c = j:IsA("Motor6D") and j.C0 or j.Attachment0.CFrame
                        local r = c - c.Position
                        local x = e[2][1] + (e[3][1] - e[2][1]) * lift
                        local z = e[2][2] + (e[3][2] - e[2][2]) * lift
                        local goal = r:Inverse() * CFrame.Angles(math.rad(x), 0, math.rad(z)) * r
                        j.Transform = j.Transform:Lerp(goal, e[4] and reach or reach * lift)
                    end
                end
            end
            local function waistC0(head, side) -- chỗ treo ngoài ba lô, tính theo đầu
                local torso, at = W.spot(side, "nv")
                if not torso then return handC0(head) end
                return head.CFrame:ToObjectSpace(torso.CFrame * at * W.goggles(side))
            end

            local function wearFromWaist(side)
                local pose, fp = waistPose(side), firstPerson()
                local weld, head
                local faded = false
                play("wear", 1.5, function(t)
                    pose(ease(0, 0.28, t) * (1 - ease(0.85, 1, t)), ease(0.36, 0.7, t))
                    if not weld and t >= 0.32 then -- tay chạm tới ba lô: nhấc kính ra
                        weld, head = makeWorn()
                        W.clear("nv")
                    end
                    if not weld then return end
                    local k = ease(0.36, 0.8, t)
                    weld.C0 = waistC0(head, side):Lerp(headSpot(), k) * CFrame.new(0, 0, -math.sin(k * math.pi) * 0.6)
                    if fp and t < 0.8 then ghostAt(ease(0.32, 0.8, t)) elseif ghost then ghost:Destroy() ghost = nil end
                    if fp and not faded and t >= 0.78 then faded = true flash() end
                end, function()
                    setOn(true)
                end)
            end

            local function wear()
                local weld, head = makeWorn()
                if not weld then return end
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local pose, fp = armPose(true), firstPerson()
                if hum then hum:UnequipTools() end -- tay trống để cầm được đèn pin / đồ khác
                local faded = false
                play("wear", 1.1, function(t)
                    pose(ease(0.05, 0.45, t) * (1 - ease(0.8, 1, t)))
                    local k = ease(0.45, 0.8, t)
                    weld.C0 = handC0(head):Lerp(headSpot(), k) * CFrame.new(0, 0, -math.sin(k * math.pi) * 0.45)
                    if fp and t < 0.8 then ghostAt(ease(0.05, 0.8, t)) elseif ghost then ghost:Destroy() ghost = nil end
                    if fp and not faded and t >= 0.78 then faded = true flash() end
                end, function()
                    setOn(true)
                end)
            end

            local function takeOff(side) -- side: treo lại ngoài ba lô; nil: tháo xuống tay
                stopAnim()
                if NV.on then sfx("off") end
                NV.stop()
                local weld = worn and worn:FindFirstChild("Handle") and worn.Handle:FindFirstChildOfClass("Weld")
                local head = plr.Character and plr.Character:FindFirstChild("Head")
                if not (weld and head) then removeWorn() return end
                NV.worn = false
                local t0, saved = tool, {}
                for _, q in ipairs(t0 and t0:GetChildren() or {}) do
                    if q:IsA("BasePart") then saved[q] = q.Transparency; q.Transparency = 1 end
                end
                local pose, fp = armPose(true), firstPerson()
                if fp then flash() end
                G.restore = function()
                    for q, v in pairs(saved) do q.Transparency = v end
                    removeWorn()
                    G.restore = nil
                end
                if side then
                    local reachPose = waistPose(side)
                    play("stow", 1.4, function(t)
                        reachPose(ease(0, 0.2, t) * (1 - ease(0.82, 1, t)), 1 - ease(0.3, 0.65, t))
                        if not worn then return end
                        local k = ease(0.2, 0.7, t)
                        weld.C0 = headSpot():Lerp(waistC0(head, side), k) * CFrame.new(0, 0, -math.sin(k * math.pi) * 0.6)
                        if fp then ghostAt(1 - ease(0.1, 0.9, t)) end
                        if t >= 0.72 and worn then -- đã treo lên ba lô
                            G.restore()
                            syncWaist()
                        end
                    end, function()
                        if G.restore then G.restore() end
                        syncWaist()
                    end)
                    return
                end
                play("off", 1.1, function(t)
                    pose(ease(0, 0.3, t) * (1 - ease(0.65, 1, t)))
                    local k = ease(0.3, 0.7, t)
                    weld.C0 = headSpot():Lerp(handC0(head), k) * CFrame.new(0, 0, -math.sin(k * math.pi) * 0.45)
                    if fp then ghostAt(1 - ease(0.1, 1, t)) end
                end, function()
                    if G.restore then G.restore() end
                end)
            end

            local function removeTool()
                held = false
                seq = seq + 1
                if tool then tool:Destroy() tool = nil end
            end
            local function giveTool(backpack)
                removeTool()
                local t = Instance.new("Tool")
                t.Name, t.ToolTip, t.CanBeDropped, t.RequiresHandle = "Kính nhìn đêm", "Kính nhìn đêm", false, true
                toolScale = fitScale()
                local handle = G.build(t, nil, toolScale)
                t.Grip = gripSpot()
                local own
                t.Equipped:Connect(function()
                    held = true
                    seq = seq + 1
                    local my = seq
                    local bag = getgenv().YDI_Bag
                    local fromBag = bag and bag.busy
                    local side = not fromBag and W.side("NVWaist")
                    if side then -- treo ngoài ba lô: lấy thẳng lên đeo (đang đeo thì treo lại)
                        task.defer(function()
                            if tool ~= t or my ~= seq then return end
                            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                            if hum then hum:UnequipTools() end
                            if NV.worn then takeOff(side) else wearFromWaist(side) end
                        end)
                        return
                    end
                    task.delay(0.1, function() -- game không tự gắn đồ vào tay thì tự gắn
                        local char = plr.Character
                        local arm = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
                        if tool ~= t or my ~= seq or not arm then return end
                        for _, w in ipairs(arm:GetChildren()) do
                            if w:IsA("Weld") and w.Part1 == handle then return end
                        end
                        own = Instance.new("Weld")
                        own.Name = "YDI_Grip"
                        own.Part0, own.Part1 = arm, handle
                        own.C0, own.C1 = CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0), t.Grip
                        own.Parent = arm
                    end)
                    if fromBag then
                        bag.after(function()
                            if tool ~= t or not held then return end
                            if NV.worn then takeOff() else wear() end
                        end)
                    elseif NV.worn then
                        takeOff() -- đang đeo: tháo xuống tay
                    else
                        task.delay(0.6, function() -- cầm một chút rồi tự đeo
                            if tool == t and my == seq and held and not NV.worn then wear() end
                        end)
                    end
                end)
                t.Unequipped:Connect(function()
                    held = false
                    seq = seq + 1
                    if own then own:Destroy() own = nil end
                    if anim == "off" then -- cất đi giữa chừng: coi như tháo xong
                        stopAnim()
                        if G.restore then G.restore() end
                    end
                end)
                tool = t
                t.Parent = backpack
            end

            function G.refresh() -- đổi skin: dựng lại đồ trong balo và kính đang đeo
                local backpack = plr:FindFirstChildOfClass("Backpack")
                local wasWorn = NV.worn
                stopAnim()
                if G.restore then G.restore() end
                if tool and backpack then giveTool(backpack) end
                if wasWorn then
                    local weld = makeWorn()
                    if weld then weld.C0 = headSpot() setFlip(NV.on and 0 or 1) end
                end
            end

            function G.destroy()
                G.dead = true
                W.clear("nv")
                stopAnim()
                NV.stop()
                removeWorn()
                removeTool()
                if overlay then overlay:Destroy() end
            end
            task.spawn(function()
                while getgenv().YDI_Goggles == G and not G.dead and gui.Parent do
                    local want = Config.NightBtn == true and not getgenv().YDI_Blocked
                    local backpack = plr:FindFirstChildOfClass("Backpack")
                    local char = plr.Character
                    local have = tool and tool.Parent and (tool.Parent == backpack or tool.Parent == char)
                    if not want then
                        stopAnim()
                        if NV.worn or worn then NV.stop() removeWorn() end
                        if tool then removeTool() end
                    elseif not have then
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if backpack and hum and hum.Health > 0 then pcall(giveTool, backpack) end
                    else -- chỉnh vị trí khi cầm trong Cài đặt
                        local fit = fitScale() -- đổi nhân vật / đổi cỡ: dựng lại kính cho vừa
                        if worn and not anim and math.abs(fit - wornScale) > 0.02 then
                            local weld = makeWorn()
                            if weld then weld.C0 = headSpot() setFlip(NV.on and 0 or 1) end
                        end
                        if not held and not anim and math.abs(fit - toolScale) > 0.02 then pcall(giveTool, backpack) end
                        local grip = gripSpot()
                        if tool.Grip ~= grip then
                            tool.Grip = grip
                            local arm = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
                            for _, w in ipairs(arm and arm:GetChildren() or {}) do
                                if w:IsA("Weld") and w.Part1 == tool:FindFirstChild("Handle") then w.C1 = grip end
                            end
                        end
                    end
                    pcall(syncWaist)
                    task.wait(0.1)
                end
                if getgenv().YDI_Goggles == G then G.destroy() end
            end)
        end)()

        NV.btn = makeTool("NightVision", "NHÌN\nĐÊM", 0.78, 0.58, {
            textSize = 12, keepFill = true,
            onTap = function() if NV.toggle then NV.toggle() end end,
            draw = function(b) -- mặt trăng lưỡi liềm và 2 ngôi sao; xám trắng như các nút khác
                local box = iconBox(b, 1)
                local function bar(x, y, w, h, round)
                    local f = Instance.new("Frame")
                    f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y), UDim2.fromScale(w, h)
                    f.BackgroundColor3, f.BorderSizePixel = Color3.fromRGB(180, 180, 184), 0
                    f.Active, f.ZIndex = false, box.ZIndex
                    Instance.new("UICorner", f).CornerRadius = UDim.new(round, 0)
                    f.Parent = box
                end
                -- trăng khuyết = hình tròn lớn trừ đi hình tròn lệch, ghép từ các vạch ngang mảnh
                local cx, cy, R = 0.457, 0.534, 0.241
                local kx, ky, r = 0.578, 0.44, 0.216
                local n = 64
                local h = 2 * R / n
                for i = 0, n - 1 do
                    local y = cy - R + (i + 0.5) * h
                    local a = math.sqrt(math.max(R * R - (y - cy) ^ 2, 0))
                    local c = math.sqrt(math.max(r * r - (y - ky) ^ 2, 0))
                    local x1, x2 = cx - a, cx + a
                    local parts = c > 0 and {{x1, math.min(x2, kx - c)}, {math.max(x1, kx + c), x2}} or {{x1, x2}}
                    for _, s in ipairs(parts) do
                        if s[2] - s[1] > 0.004 then bar((s[1] + s[2]) / 2, y, s[2] - s[1], h * 1.35, 0) end
                    end
                end
                -- ngôi sao 4 cánh: ô vuông nhỏ ở giữa + 2 nét thon
                for _, st in ipairs({{0.647, 0.371, 0.19}, {0.724, 0.569, 0.11}}) do
                    bar(st[1], st[2], st[3], st[3] * 0.16, 0.5)
                    bar(st[1], st[2], st[3] * 0.16, st[3], 0.5)
                    bar(st[1], st[2], st[3] * 0.34, st[3] * 0.34, 0.3)
                end
                return box
            end,
        })
    end

    -- ===== Đèn pin: vật phẩm trong balo (chỉ có ở máy mình); cầm lên thì hiện nút bật / tắt =====
    do
        if getgenv().YDI_Flash then pcall(getgenv().YDI_Flash.destroy) end
        local RunService = game:GetService("RunService")
        local TweenService = game:GetService("TweenService")
        local plr = game:GetService("Players").LocalPlayer
        local FL = {on = false, parts = {}, power = 0, since = 0, equipped = false}
        getgenv().YDI_Flash = FL
        local SEG = 60 -- một đèn Roblox chiếu tối đa 60 stud; muốn xa hơn thì nối thêm đèn phía trước
        local WARM = Color3.fromRGB(255, 241, 214)
        local RED, GREEN = Color3.fromRGB(200, 55, 50), Color3.fromRGB(70, 220, 110)

        -- tiếng bật / tắt (MP3 mã hoá base64); máy không hỗ trợ thì dùng tiếng tách có sẵn của Roblox
        local CLICK = {on = "UklGRtQ6AABXQVZFZm10IBAAAAABAAEAIlYAAESsAAACABAAZGF0YbA6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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KgAiAB0ADQAFAO3/7P8JABIADQAaABgA8/8BABsAIgA5AEEAOgA0ACEAGwAPACcAFgAoACQADAAhAAQALQBLABoAAgDs//b/DwAPAPv/CwD1/8//2f/a/wUABAASAAkAAAAIAO3/4f////H/8/8OAAoA/f/4/wcA5/8EABcA7f/8/+X/4P/3/xIACwDg//P/9P/o//v/9P/y/+v/4P/j/+n/8//r/+b/4//v/+f/BAAKACUAFgD4/wwA4f/b/+3/9P/6/xkAJgA1ACkAAwAmACcAFwALAAgAFwAtADUAPABJAD4AOwAcABQALgBAAC0AIQAsABsAEAAQACYAHQAAAAkAJwAyABEAEgAlACwAJwAvAC0AMwAcAPn/BQATACsALQAxADIAGAABANn/9f8GABoAMwAhABMA8P////P/5v/i/+T/8v8DAPL/4//S/9T//f8PABkAHwAiAAIACwAxABUAFAARAPj/9f/+/wwA7P/l/9L/1v/i/+X/9v/z//b/9P8DAAkA9P/q/+7/8f/7/x0ACgAYACoADwAjAAcA/f8GADAAOQAiADEAEgAIAA8AKgApAB8A///6/wgA9v8SABsAKQAiAB8AOgA7ADoAMAAsAEMAJwAeACIAKAA1ABoAGAArACIADgAMAB0AHADw/wUALABCABUA/v8SAAUALgAuACcAIwAdACYAKwAjABoAMgAnACkAGwDy/9v/9v8SACMAGwD2//f/8v/f/9P/6v/z//H/5//9/+7/8v8PAPT/GgADAPv/+//2/woACgACAAsADAD+/xAA///z/+X/5v/w/wQA/f8TAAkA+f8CAPv/CAAIABgAKQAfABYAGgAXABQAIgApABoABADy/wAACQAJAAAA9//9/wgAHAAcAP//9P8UACoADwALAAMACQAIAOb/7f8FABAAFwAcABUAAwDz//3/BwAIABsALwAqACcAGQAHAAUADgATABQAJQAFAAMAEgAYAAgAFgA7AAwADgAAAPj////q//P/BwAJAOH/DAAZAPv/DQAdACcAAAARABoA+v/y/+j/AADl/wEAHgADABIAAwD//woADADw/+r/AQAaAB8ADQDt/+T/+f8LAAEAFQAiAB0ADwD+//7/9//y/wsAHgAeABsADwAJAA4AGQAWACwAJQAVABYABwAIAAoA5v/h/8v/2v/6//b/5v/g/9L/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",
            off = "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3f8YACYA7P/b//3/DAD7//H/FwD9//X/AAAOAOv/1v/x/xQABADv/+P/EgD5/93//f/x/wEA1f/m/xIABADt/+r/AAD6/+z/5P/Y//D/EADz/+v/7f/0/xEA+f/h//X/BwALAOb/+f8eAP7/5//0/wgAFQAEAOv/DQD7/wAACQAAAAAA9v/x/xkAGQDg//P///8OAPP/8v8WAAgABwAIAP//+P/z//D/BgAUABQA/P/9/+r/BwANAPP/CAD//wUA/P8FAAYACwD6/+j//f8VAAkA7//3//j/HwANAOv//f/9/wMA+f/4/wcA9v/6/xUA7f/3/wkA+f8AAAYA8P8BABsABAD9//7/CQDu/wUAGQD6/wQACQANAAkAFwD0/+7/EwAmAA4A+/8UAAoAHQAHABEA8/8CADAACQAQABIADgALAAEAIwD7/wgAJAD//xYA/v/1/xQABwAJAPf/AQAHAPz/CgD0/xEACgAJAAkA3//9/yIAAgAEAPb///8LAOn/8/8CAAUAAgADAPb/CQAHAAgA+f/m/xIACADz/+7/+P8VAAAA+v/r/wEACADw////9f/1//X/BwD1/+D/5f8DAPr/3P/h////CADo/+v/FAAEAOL/6v/t////EADk/9j/9f8EABAA7P/n//L/BQAeAPv/9//0/wEADwACAAUA/P8CAA4ACwACAAQA+P8HABQADwAOAPP/8f/z//3/EQDu//j/8v8QAAQA9v/4/+n/BAAGAPj/+P/w//T/9P/7/woA/f/w/wcA///p//b/EgD9/+j/AAAFAAMA7f/w/xMACgAIAPv/BwAIAOn/+f8DAAYABQD8/woAIADx/wAABQAPAA0A8f8EABYAFgACAPn/CAAgAA4AAwAcABEABAARACYAFQD+/xEAFwATABMAEQALABAAGwAFABEAGQD+/wcAKAAJAAwABQACAA4AEgAGAAQABgAWAAcAAQAFAAYADgAFAAgA/f///wcA+f/4//j/BgD+//j/DwD1/wkA///8/wYA9P/0//f/BgAFAO//CADs////DgD0//z/6f8GAA4A9//2//n//f8BAAEA9//7/wIAEQAKAO3//v8eAP//8P/7/wkADQD1/wQA+//x/w8AAwAIAPL/8v///xMA///f/+r/AgADAO3/6//w//z/7//1/wUA5P/p//X////x/93//P/4//3/7v/r//r/9v/r/+f/AAD6//P/8//4//r/6//1//b//f/w//3//v/2//3/+f/1//j/GQABAPj/+f8FAAMA9v/w/wEADAADAP//AQD+/wUABQD0//j/AQAMAPr/8//7/w4A8P8EAAwA9P/y//r/DgD///j/AgD//wYA9v8CAAEAAAD5/wsADgD9//T/BQARAP3/AwAAABcACQD//wAAAAASAPz/AQABAPf/AAD5/wYA+P/0//7//f/z/wQADADw//7/CAAAAP//AQAHAPb/AwD6/xMAFwD1//n/FgAcAAEAAQAHABkAGAD2/woACQANABUABgADAAMADwAWAAoAAgANAA0ACwAMAAoABwANAAIABQALAAwA9P8PAAwA9v/0/wMAAAD5/wAA/P8AAPn/9////wcA/v/1/wIAAAAJAPn/8v/2//n/CAADAPn/+v8BAPv/AQAFAAMABgDz/wQADgD2/wgADgD8//j/CgAsAAwA6v/1/xEAIwAOAOb/8/8TABwAAADz////DQAKAAUAAAD+/wgADwAGAP7//v8GAAYAAwD+//z/DgAKAPH/BAABAAkABQD1//v//v8BAPv//P/5//7/+P/6//3/6//9//T/9P8AAPr/8//y//j//P/0/+3/8P/3//z/9P/q//z////8/+b/7v8DAPf/9f/0//j//f/0//n/+/////D//v////3////1/wMA/P/z/wYAAAD5/wIA///2/wgABQAWAPz/5v8HABsADQABAPH/DwAZAAwADQDz/wEADwAUAA8A/P8BAP//EwANAPf//P8LABoAAgD3/wYAEQD8//3//P8AAAwAAwD8/wEADAAIAPX/AgAMABAACwAEAAcAAQAAAAMABAD+/w0AAgACAAkA+/8KAAMAAQAJAP//CwATAA8A+//6/xAACwABAP3/BwAOAA0ABAALAAgA9/8IAAMACQAEAPz/AAD+/w4A9//3//7//f8AAPX//v/0//z/+P/7//3/9P/0//T/8P/2/wAA7//w//H/9P/2//X/7//t//7/AQD0/+3/9f/y//T/8//0//T/8f8AAPT/+f/7//L/9P/0/wgA9//9//z/+P8FAAgA9f/+/wQAAwD///3/9/8GAAQABQADAAAA/P/5//v/BAD7//j////3/wQAAQAEAAMA7f/9/w4AAwD8////9/8AAAQA/P////z/BQD//wEAAAD//wQAAAD+/wEACwD1////BgAMAPr/+v8LAAYABgABAAEACgAGAAYAAAD5/wIADQANAPX/+P8EABMACQD3//T//f8EAAAAAAD3//r/AAALAAIA9P8DAAgABAD8/wEACAAJAAAAAQAGAAkAAwAEAA4ACwD+/wkADwACAPz/+f8LAAgA//8EAPr/BwAFAP7/+P8AAAcA/v/5//3//v/2////AQADAPb/9//6////AwD0//T//v/4//T//v8JAPL/7/8KAAQA9f/0//7/BQAEAPj//v8CAAQA/v///xMABAAAAAoACQADAAQACgAPAA0AAAD9/wcACwALAP7///8KAAoADwAEAAEADwAQABEAAwD4/wcACwAAAAAA+v8EAAkAAgACAPj/+/8PAAMA/f/9/wcAAwAKAPz//v///wgAAwDz/wQA/v/7/wsA/v8FAAIAAQAJAAkA///z/wMAEQAQAP//+f8FABUACgAAAPj/BgARAAcAAgD9//7/DgAGAAIAAQAJAAoA/v8BAP7/AAAEAAIA+//8/wAA///w//b/AQD8//n/9//9//n/9f/5//z/+f/5//T/9//8//f/9f/x//v/BQD2/+n/8/8KAP7/8v/3/wAA/f/3//z/AwD7//7/9/8DAAIA+P/z/wMAAgD4//v/AAADAP3/9v////z/9f8CAP7/7v/1//f/AgABAO3/8f/9/wIA///8//T/CAAEAPn/+f8AAAMAAQAAAAAA//8LAAgAAQD9/wUAEgAJAPf/+/8HAA8ACgD+//v///8IAP///f8KAPz/BAABAPv/BgACAPv/AAADAAEAAgAAAAcAAgD//wUAAAAGAAQA//8FAAkACwALAP7/BAAQAAEABQAKAAoADwAJAAEACwAOAAkACAALABAACAAMAA0ABgANAAwACQALAAoACwAKAAsABwAJAAcACAAAAPj/BwD///7////+//v/9//+//v/AAD8//j/AQADAPr/9v8AAPr/+//8//n/8v/6//v/AAD7//X//f8FAAYA///6/woACAABAAEA/f8BAP7/BQD5//f/BAD9//3/9f/2/wIA+f/4//T//v8BAO//+P/1//P/BQD2/+n/8//5//H/8v/+////9P/w/wIABAD+//b//f8GAAcAAwD//wQAAgAIAAgAAwD9/wYABgADAAEA//8LAAYA/f8EAAQAAQD+//z//v/8////+v/1//7/8//7//r/+P/+//P//f8HAPz/+/////z/BwAFAPr/+v8HAAQA/v8CAAgAAAABAAIACQD+/wQABgD+/w0AAwAEAAgA//8EAAkA/v/+/wQA/P8BAAYAAQD7//7/BwAJAAIA+v8DAAQACAABAPP/AgAAAAAA/P/7/wIA/f/7/wAA/P/2/wQA///6//3/+v/8//n/+f/2//3/9v/1//r/+P/6//b//P/8//L/8f/9//z/+//5//7/AwD///3/AwABAPv//f8EAAMA/v/3//3/CQAGAPv/+f8HAAkABAD//wMACAAMAAEABQADAAcACgACAAIACgAEAAgA/P/7/wQAAgACAAAA+//+/wYA+//+//n/BwANAPP/+f8FAAcABAAHAP//CAAAAAYACAAHAAMAAwAKAAwA/f/9/wEA8P8AAAYA+//6//r/+v/2//b/+f////z//P/6//3/9v/2//r/9f/6//P/+f8AAP7/+v/t//j/CAABAPz/8//1/wYAAgABAPr/+P8BAAkA+//7//3/9////wMABQD+//P/+P8HAAQA+f/5/wAACgD///3//P////z/+v8DAAMA/f/6//j/BgADAPv/+v8AAAEA///+////BQD7//P//v8DAAMA/P/+////+/8OAA8A8//1/xMA9/8TAPD/+/8HAAwABAAEAAgABwD//wsABAAJAAkACwAFAA8ACQAMABAADwAPAAoAGQANAA0AEQASABAACwAJAAgAEAATAAUABgAIAA8AEwAPAAQAEgATAAoACQAIAA8ACAAJAA8ACwABAAwABwD+/wYAAQAHAAcA/v///wMAAAD6//v/BQAHAPn/9v///wIA/f/5//z/CwAAAP7/AwD8//7//f/+/wMA/v/x/wQADAAAAP7/8v8JAAUA9v/6//f//f8FAP3/9f8EAAEA9/////z/AgAAAPz/+P8DAAEA8f8HAPz///////n/BAAAAPv//f8IAAIA+P/7/wIABAACAPX/AwADAPj/+P/9//3/+f/4//j//P/4//f/9f/y//j/+f/5//n/8//1//T/+v/3//H/8P/w//z/7//u//z/7P/3//v/+f/9//r/+f/6//v/DgD//+///P8MAAYABAD7//7/EgAPAAIA9/8LABMAFAADAP7/FwATABAABgAHABkAAwANABIAAQAEAAwABQANAAAAAAD2/wAABgD+//n/+P8AAAIA+f/w//b//v/6//v/+//z//r////7/+//9//8/wEA+//r//f/AgD5//P/8//8//v/7f8BAAoA9f/x//L/+f/2//r/9//4//X/+P/9//r/9f/v/wMA///6//f/8f/9/wMA/P/4//7/9v/7/wEA7//5//n/8v8FAAYA+//3//X/CAD//wAAAwD7//T/AgAKABIA+//W/+j/EgAIAAAAzf/s/zAAEgD3/9X/4v8TAAAA8/8IABIA9//w/xgAJgAAAOv/7v8oADwACwD5//T/BQAmABwAAgD1/wAAGwAZABMABAD2/xIAEwAZABIAAwAIAAoAEAAXAAcABwAJAAcAEgAVAAIACAAFAAsAFAAFAA4ADAD+/wQACQACAAAABAAKAAoA+v8AAAQA/v////v/+f8GAPv/AAD+/+P/9P8HAPP/9f/s//T/+f/9//7/7v/k/wUA6f/9/wQA7//y/wQA9v8DAAsAAwD1/wgABwAdAAYA1f/y/xoAEAAAAPj/AgD5//r/BgAKAAEA//8FAB4AIQD7/+7/DQAYABAA///4/wkAEAADAAUABQD7//3/AQAGAAAA+//+/wMABQAEAAMABAD9/wAABgAFAAQAAQADAAkAAQADAAYABQD8//z/AQADAP7/+v8DAAEA/v/5/wUA//8AAPz/AAAJAP7/9v8EAAMA/v/4//z/BAABAPj//f/3//n//P/5//j/9P/1//f//P/8//r/8f/0//z/AAD7//X/AAAEAP7/+f8AAAMAAwABAPj/BgAGAAQAAgACAAYABAAGAAoABgAAAAgACwADAAUA+v/7/wsADAABAAEAAAAIAAgAAgADAAQADAABAAgADwAHAAQAAAAHAAgACwADAPv/BQAGAAMAAgD6/wEAAQD7/wMA/v/8////9/8DAP3/+//8//7//v/8//3//v/7//f//P/1//v/AAD2//T//f/9//T/9f/5//3/AAD3//f//P/9/wEA+v/t//f/AAD9//T/8v8CAP7//f/6//r/AQD9//r//f////3/+f/6/wYABwD4//f/BAAIAP3/BAAJAAUACAAFAAIACwAIAAgACgAJAAsADQAMAAsABQAHAAcACQAFAAYABgAAAAUABQACAPn/9/8GAAIA9//5//z/AgD2//j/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"}
        local function clickId(key)
            local ok, res = pcall(function()
                local make = getcustomasset or getsynasset
                local path = "YDI_fl_" .. key .. "_v2.wav"
                if not isfile(path) then
                    local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                    local out, acc, bits = {}, 0, 0
                    for c in CLICK[key]:gmatch("[%w%+/]") do
                        acc, bits = acc * 64 + abc:find(c, 1, true) - 1, bits + 6
                        if bits >= 8 then
                            bits = bits - 8
                            out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                            acc = acc % (2 ^ bits)
                        end
                    end
                    writefile(path, table.concat(out))
                end
                return make(path)
            end)
            return ok and res or "rbxasset://sounds/clickfast.wav"
        end

        local sounds = {}
        local function playClick(key)
            local vol = math.clamp(tonumber(Config.FlashVol) or 100, 0, 10000) / 100
            if vol <= 0 then return end
            local SoundService = game:GetService("SoundService")
            local s = sounds[key]
            if not (s and s.Parent) then
                s = Instance.new("Sound")
                s.Name, s.SoundId, s.Volume = "YDI_Flash_" .. key, clickId(key), 2
                s.Parent = SoundService
                sounds[key] = s
            end
            -- Sound.Volume tối đa 10: muốn to hơn phải khuếch đại thêm bằng SoundGroup (tối đa 10)
            local total = 2 * vol
            local group = sounds.group
            if not (group and group.Parent) then
                group = Instance.new("SoundGroup")
                group.Name, group.Parent = "YDI_FlashGroup", SoundService
                sounds.group = group
            end
            group.Volume = math.clamp(total / 10, 1, 10)
            s.Volume, s.SoundGroup = math.clamp(total / group.Volume, 0, 10), group
            if not s.IsLoaded then -- file chưa tải được: vẫn có tiếng tách của Roblox
                local b = sounds.backup
                if not (b and b.Parent) then
                    b = Instance.new("Sound")
                    b.SoundId, b.Volume, b.Parent = "rbxasset://sounds/clickfast.wav", 1, SoundService
                    sounds.backup = b
                end
                b.Volume, b.SoundGroup = math.clamp(total / group.Volume, 0, 10), group
                SoundService:PlayLocalSound(b)
                return
            end
            SoundService:PlayLocalSound(s)
            if total > 100 then -- trên 5000%: phát chồng thêm một lớp
                local extra = s:Clone()
                extra.Volume = math.clamp((total - 100) / 10, 0, 10)
                extra.Parent = SoundService
                extra:Play()
                game:GetService("Debris"):AddItem(extra, 3)
            end
        end
        local function loadClicks() -- tạo sẵn để lần bấm đầu đã có tiếng
            for _, key in ipairs({"on", "off"}) do
                if not (sounds[key] and sounds[key].Parent) then
                    local s = Instance.new("Sound")
                    s.Name, s.SoundId, s.Volume = "YDI_Flash_" .. key, clickId(key), 2
                    s.Parent = game:GetService("SoundService")
                    sounds[key] = s
                end
            end
        end

        -- ===== Skin đèn pin: {id, tên, dáng, thân, tay cầm, viền, đầu đèn, ánh sáng} =====
        local SKINS = {
            {"denvang",  "Đen Vàng",    "classic",  "16161A", "0A0A0C", "D4A548", "1C1C21", "FFF1D6"},
            {"vangden",  "Vàng Đen",    "classic",  "E8B326", "151518", "1B1B1F", "F0BE30", "FFF1D6"},
            {"tacchien", "Tác Chiến",   "tactical", "1B1F2C", "10121A", "2A3045", "141722", "FFE7A0"},
            {"denbac",   "Đen Bạc",     "maglite",  "121214", "1E1E22", "B9BEC6", "17171A", "F4F8FF"},
            {"xachcam",  "Xách Cam",    "lantern",  "F5A314", "3A3C48", "3A3C48", "E8940C", "FFF0D0"},
            {"socvang",  "Sọc Vàng",    "striped",  "EBA900", "17171A", "101012", "E0A000", "FFF4DC"},
            {"dodend",   "Đỏ Đen",      "tactical", "B3202A", "151517", "1A1A1D", "8E161F", "FFE9D0"},
            {"xanhbien", "Xanh Biển",   "classic",  "1668C4", "0F2038", "C9D3DF", "1256A6", "E4F2FF"},
            {"xanhla",   "Xanh Lá",     "striped",  "3FA34D", "14261A", "101712", "358C42", "F2FFE4"},
            {"hong",     "Hồng Phấn",   "classic",  "FF8FBE", "7A2E52", "FFFFFF", "FF79AE", "FFE4F0"},
            {"tim",      "Tím Mộng",    "tactical", "6B3FB5", "22143D", "C7A6FF", "573198", "EBDDFF"},
            {"trangvang","Trắng Vàng",  "classic",  "EDEDE8", "B9B9B4", "D4A548", "F7F7F2", "FFF6DE"},
            {"bac",      "Bạc",         "maglite",  "AEB4BD", "6C727C", "E6EAF0", "9BA1AB", "F4F8FF"},
            {"vangkim",  "Vàng Kim",    "maglite",  "E2B13C", "8A6416", "FFF0B0", "D7A22A", "FFEFC0"},
            {"dong",     "Đồng Cổ",     "classic",  "9C5B34", "3E2416", "D99A6C", "82482A", "FFD9A8"},
            {"quandoi",  "Quân Đội",    "tactical", "4E5B31", "262C18", "8A8F5A", "404B28", "FFF2C8"},
            {"canhsat",  "Cảnh Sát",    "maglite",  "101828", "0A0E18", "3D7BFF", "0D1422", "E8F0FF"},
            {"cuuho",    "Cứu Hộ",      "lantern",  "D7261E", "F2F2F2", "F2F2F2", "B81D16", "FFF1D6"},
            {"thobien",  "Thợ Mỏ",      "lantern",  "2E3138", "E8B326", "E8B326", "23252B", "FFDFA0"},
            {"neonxanh", "Neon Xanh",   "striped",  "0E1216", "00E5FF", "00E5FF", "121820", "A8F6FF"},
            {"neonhong", "Neon Hồng",   "striped",  "140E18", "FF2FB3", "FF2FB3", "1C1222", "FFC2EA"},
            {"dungnham", "Dung Nham",   "tactical", "1A100E", "FF5A14", "FF8A1E", "2A140E", "FFB060"},
            {"bangia",   "Băng Giá",    "tactical", "CDEBFA", "5AA9D6", "FFFFFF", "A9DCF5", "D6F3FF"},
            {"keongot",  "Kẹo Ngọt",    "striped",  "FFF1F6", "FF6FA5", "6FD6FF", "FFD9E8", "FFF0F6"},
            {"halloween","Halloween",   "lantern",  "FF7A00", "151018", "6A2BA8", "1C1420", "FFB347"},
            {"noel",     "Giáng Sinh",  "striped",  "C4161C", "FFFFFF", "1E8E3E", "A81218", "FFF1D6"},
            {"nganha",   "Ngân Hà",     "classic",  "1C1446", "0D0924", "8C7BFF", "281C62", "DCD6FF"},
            {"lucbao",   "Lục Bảo",     "maglite",  "0F7A5C", "06382A", "E2C268", "0C6A4F", "E6FFF4"},
            {"ruby",     "Ruby",        "classic",  "8E0F2E", "3A0512", "E8C27A", "A31337", "FFE6E0"},
            {"go",       "Gỗ Mộc",      "classic",  "8A5A32", "4A2E18", "C9A24A", "76492A", "FFE0B0"},
            {"phacam",   "Pha Cam",     "spot",     "F7A616", "3B3D4C", "34364A", "EC960C", "FFF6E8"},
            {"phaden",   "Pha Đen",     "spot",     "1C1D22", "101114", "D4A548", "26272E", "FFF1D6"},
            {"phado",    "Pha Đỏ",      "spot",     "CF2A26", "2A2C34", "26272F", "B01F1C", "FFF4E4"},
            {"phaxanh",  "Pha Xanh",    "spot",     "1F74D0", "17304E", "D5DEE8", "1A63B4", "E6F3FF"},
            {"pharung",  "Pha Rằn Ri",  "spot",     "56632F", "23281A", "1D2016", "454F26", "FFF2C8"},
        }
        local PARTS = {body = 4, grip = 5, ring = 6, head = 7, light = 8}

        -- ===== Chỉ số gốc từng đèn: {độ sáng, độ rộng (độ), độ xa (stud), thời lượng pin (phút)} =====
        -- đèn to (dáng lantern / spot): +10% độ rộng và độ xa; đèn nhỏ: +10 độ xa, +5 độ sáng
        do
            local BASE = {
                denvang = {55, 65, 130, 7.18}, vangden = {60, 72, 115, 6.24},  tacchien = {78, 48, 200, 3.18},
                denbac = {66, 40, 240, 5.53},   xachcam = {50, 95, 90, 8.82},  socvang = {48, 78, 110, 8.35},
                dodend = {72, 55, 170, 3.65},   xanhbien = {52, 82, 105, 7.41}, xanhla = {45, 70, 125, 9.06},
                hong = {40, 90, 80, 7.88},     tim = {65, 60, 160, 4.59},      trangvang = {70, 68, 110, 4.82},
                bac = {62, 45, 220, 6.47},      vangkim = {82, 38, 260, 2.24},  dong = {35, 75, 85, 9.76},
                quandoi = {68, 52, 180, 8.12}, canhsat = {80, 42, 230, 3.88},  cuuho = {70, 85, 120, 5.76},
                thobien = {58, 75, 100, 10}, neonxanh = {85, 62, 120, 2.47}, neonhong = {76, 88, 90, 2.71},
                dungnham = {90, 50, 150, 2}, bangia = {74, 46, 210, 4.12},   keongot = {38, 100, 70, 7.65},
                halloween = {42, 92, 95, 9.29}, noel = {64, 80, 100, 6.71},    nganha = {72, 70, 150, 4.35},
                lucbao = {60, 36, 280, 5.06},   ruby = {84, 58, 140, 3.41},     go = {32, 66, 100, 9.53},
                phacam = {75, 80, 180, 5.29},   phaden = {88, 58, 260, 2.94},   phado = {68, 98, 140, 6},
                phaxanh = {62, 68, 230, 6.94},  pharung = {56, 74, 190, 8.59},
            }
            function FL.stats(skin)
                local b = BASE[skin[1]] or BASE.denvang
                local big = skin[3] == "lantern" or skin[3] == "spot"
                return {
                    big = big,
                    bright = big and b[1] or math.min(100, b[1] + 5),
                    width = big and math.floor(b[2] * 1.1 + 0.5) or b[2],
                    range = big and math.floor(b[3] * 1.1 + 0.5) or b[3] + 10,
                    mins = b[4],
                }
            end
            -- mức pin từng đèn (0..1), giữ qua các lần chạy lại script
            getgenv().YDI_FlCharge = getgenv().YDI_FlCharge or {}
            FL.charge = getgenv().YDI_FlCharge
            getgenv().YDI_FlRecharge = getgenv().YDI_FlRecharge or {}
            FL.recharge = getgenv().YDI_FlRecharge -- đèn đã cạn: số giây cần để sạc đầy
        end
        local byId = {}
        for _, k in ipairs(SKINS) do byId[k[1]] = k end
        local function skinNow() return byId[Config.FlashSkin] or SKINS[1] end
        local function hexColor(h)
            h = tostring(h or ""):gsub("#", "")
            if not h:match("^%x%x%x%x%x%x$") then return nil end
            return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
        end
        -- màu người chơi tự chọn đè lên màu của skin
        local function colorOf(role, skin)
            local custom = not skin and type(Config.FlashColors) == "table" and hexColor(Config.FlashColors[role])
            return custom or hexColor((skin or skinNow())[PARTS[role]])
        end

        -- dựng mô hình vào "root" (Tool thật hoặc Model xem trước); skin = nil -> skin đang chọn + màu tự chọn
        local function buildModel(root, skin)
            local shape = (skin or skinNow())[3]
            local BODY, GRIP, RING, HEAD, LIGHT = colorOf("body", skin), colorOf("grip", skin), colorOf("ring", skin), colorOf("head", skin), colorOf("light", skin)
            local function part(name, size, color, material)
                local p = Instance.new("Part")
                p.Name, p.Size, p.Color, p.Material = name, size, color, material
                p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
                p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
                return p
            end
            local handle = part("Handle", Vector3.new(0.3, 0.3, 1.2), Color3.new(), Enum.Material.Metal)
            handle.Transparency = 1
            handle.Parent = root
            local function weld(p, offset)
                local w = Instance.new("Weld")
                w.Part0, w.Part1, w.C0 = handle, p, offset
                w.Parent = p
                p.CFrame = handle.CFrame * offset
                p.Parent = root
                return w
            end
            local function paintRole(p, role)
                if role then p:SetAttribute("YDIRole", role) end
                return p
            end
            local function tube(name, z, length, dia, color, role, material, y)
                local p = part(name, Vector3.new(length, dia, dia), color, material or Enum.Material.Metal)
                p.Shape = Enum.PartType.Cylinder
                weld(p, CFrame.new(0, y or 0, z) * CFrame.Angles(0, math.pi / 2, 0))
                return paintRole(p, role)
            end
            local function block(name, size, offset, color, role, material)
                local p = part(name, size, color, material or Enum.Material.SmoothPlastic)
                weld(p, offset)
                return paintRole(p, role)
            end
            local plastic = Enum.Material.SmoothPlastic
            local switchY, glassDia, lensY, previewY, previewDist = 0.17, 0.48, 0, 0, 3.8
            -- n chi tiết nhỏ xếp vòng quanh trục đèn (gân chống trượt, răng viền, ốc...)
            local function around(name, n, radius, size, z, color, role, material, y)
                for i = 0, n - 1 do
                    block(name .. i, size, CFrame.new(0, y or 0, z) * CFrame.Angles(0, 0, math.pi * 2 * i / n) * CFrame.new(0, radius, 0),
                        color, role, material or Enum.Material.Metal)
                end
            end
            -- khối bát giác (4 thanh xoay đều)
            local function octagon(name, z, depth, width, color, role, material, y)
                for i = 0, 3 do
                    block(name .. i, Vector3.new(width, width * 0.4142, depth - i * 0.001), CFrame.new(0, y or 0, z) * CFrame.Angles(0, 0, math.rad(45 * i)),
                        color, role, material)
                end
            end
            -- móc dây đeo ở đuôi
            local function loop(z, y)
                for i, x in ipairs({-0.07, 0.07}) do
                    block("Loop" .. i, Vector3.new(0.035, 0.035, 0.12), CFrame.new(x, y or 0, z + 0.05), RING, "ring", Enum.Material.Metal)
                end
                block("LoopEnd", Vector3.new(0.175, 0.035, 0.035), CFrame.new(0, y or 0, z + 0.12), RING, "ring", Enum.Material.Metal)
            end
            if shape == "tactical" then -- đầu to, thân có hộp công tắc và 2 chấm
                tube("Body", 0.1, 1.15, 0.32, BODY, "body")
                tube("Tail", 0.72, 0.14, 0.36, GRIP, "grip", plastic)
                block("Box", Vector3.new(0.36, 0.2, 0.5), CFrame.new(0, 0.06, -0.22), BODY, "body")
                for i, z in ipairs({-0.14, -0.02}) do
                    for _, x in ipairs({-0.185, 0.185}) do
                        block("Dot" .. i, Vector3.new(0.02, 0.06, 0.06), CFrame.new(x, 0.05, z), RING, "ring", Enum.Material.Neon)
                    end
                end
                tube("Neck", -0.6, 0.18, 0.46, GRIP, "grip", plastic)
                tube("Head", -0.88, 0.4, 0.64, HEAD, "head")
                tube("Bezel", -1.06, 0.06, 0.68, RING, "ring")
                around("Tooth", 8, 0.305, Vector3.new(0.09, 0.07, 0.09), -1.1, RING, "ring")
                around("Fin", 12, 0.315, Vector3.new(0.035, 0.035, 0.24), -0.86, GRIP, "grip", plastic)
                around("Rib", 10, 0.16, Vector3.new(0.035, 0.02, 0.4), 0.38, GRIP, "grip", plastic)
                tube("TailRing", 0.64, 0.04, 0.37, RING, "ring")
                tube("TailButton", 0.81, 0.06, 0.2, RING, "ring")
                loop(0.8, -0.13)
                switchY, glassDia = 0.19, 0.54
            elseif shape == "maglite" then -- thân dài trơn, đầu loe, kính trắng
                tube("Body", 0.08, 1.3, 0.3, BODY, "body")
                tube("Grip0", 0.3, 0.5, 0.315, GRIP, "grip", Enum.Material.Fabric)
                tube("Tail", 0.76, 0.12, 0.34, BODY, "body")
                tube("TailRing", 0.83, 0.03, 0.3, RING, "ring")
                tube("Neck", -0.64, 0.14, 0.4, HEAD, "head")
                tube("NeckRing", -0.72, 0.03, 0.47, RING, "ring")
                tube("Head", -0.89, 0.3, 0.52, HEAD, "head")
                tube("Bezel", -1.055, 0.05, 0.56, RING, "ring")
                around("Knurl", 14, 0.153, Vector3.new(0.025, 0.02, 0.5), 0.3, GRIP, "grip")
                tube("MidRing", -0.02, 0.03, 0.33, RING, "ring")
                tube("BackRing", 0.6, 0.03, 0.33, RING, "ring")
                tube("HeadLine", -0.82, 0.025, 0.535, RING, "ring")
                tube("TailButton", 0.86, 0.04, 0.18, GRIP, "grip", plastic)
                loop(0.82, -0.12)
            elseif shape == "lantern" then -- đèn xách: thùng vuông, đầu bát giác, tay cầm phía sau
                block("Grip0", Vector3.new(0.18, 0.2, 0.75), CFrame.new(0, 0, 0.12), GRIP, "grip")
                block("Body", Vector3.new(0.5, 0.58, 0.55), CFrame.new(0, -0.1, -0.56), BODY, "body")
                block("Tail", Vector3.new(0.5, 0.56, 0.12), CFrame.new(0, -0.1, 0.52), BODY, "body")
                block("BottomBar", Vector3.new(0.3, 0.1, 0.8), CFrame.new(0, -0.34, 0.08), BODY, "body")
                for i = 0, 3 do
                    block("Head" .. i, Vector3.new(0.68, 0.3, 0.22), CFrame.new(0, -0.05, -0.94) * CFrame.Angles(0, 0, math.rad(45 * i)), HEAD, "head")
                    block("Bezel" .. i, Vector3.new(0.73, 0.32, 0.06), CFrame.new(0, -0.05, -1.04) * CFrame.Angles(0, 0, math.rad(45 * i)), RING, "ring")
                end
                around("Screw", 8, 0.33, Vector3.new(0.045, 0.045, 0.02), -1.07, GRIP, "grip", nil, -0.05)
                for i, x in ipairs({-0.26, 0.26}) do
                    block("Trim" .. i, Vector3.new(0.02, 0.07, 0.46), CFrame.new(x, -0.1, -0.56), RING, "ring")
                end
                block("TailPlate", Vector3.new(0.34, 0.38, 0.04), CFrame.new(0, -0.1, 0.59), GRIP, "grip")
                loop(0.6, -0.1)
                switchY, glassDia, lensY, previewY = 0.21, 0.6, -0.05, -0.08
            elseif shape == "striped" then -- 3 khoang cao su, đầu lục giác
                tube("Body", 0.1, 1.15, 0.34, BODY, "body")
                for i = 0, 2 do tube("Grip" .. i, 0.06 + i * 0.22, 0.09, 0.37, GRIP, "grip", plastic) end
                tube("Tail", 0.72, 0.12, 0.38, BODY, "body")
                tube("NeckRing", -0.55, 0.05, 0.38, RING, "ring")
                tube("Neck", -0.66, 0.18, 0.42, BODY, "body")
                for i = 0, 2 do
                    block("Head" .. i, Vector3.new(0.52, 0.3, 0.28), CFrame.new(0, 0, -0.89) * CFrame.Angles(0, 0, math.rad(60 * i)), HEAD, "head", Enum.Material.Metal)
                end
                tube("Bezel", -1.045, 0.05, 0.55, RING, "ring")
                around("Tooth", 6, 0.275, Vector3.new(0.12, 0.05, 0.07), -1.08, HEAD, "head")
                tube("TailRing", 0.62, 0.04, 0.39, RING, "ring")
                tube("TailButton", 0.81, 0.06, 0.22, GRIP, "grip", plastic)
                loop(0.8, -0.13)
            elseif shape == "spot" then -- đèn pha to: thân trụ, tay cầm phía trên, mặt đèn bát giác
                local cy = -0.46 -- tâm thân đèn nằm dưới tay cầm
                tube("Body", -0.2, 0.92, 0.66, BODY, "body", plastic, cy)
                tube("BodyFront", -0.69, 0.1, 0.72, HEAD, "head", plastic, cy)
                tube("BodyBack", 0.3, 0.1, 0.7, HEAD, "head", plastic, cy)
                tube("Tail", 0.38, 0.07, 0.56, GRIP, "grip", plastic, cy)
                tube("TailCap", 0.43, 0.04, 0.3, RING, "ring", nil, cy)
                octagon("Neck", -0.79, 0.12, 0.82, HEAD, "head", plastic, cy)
                octagon("Bezel", -0.95, 0.22, 0.98, RING, "ring", plastic, cy)
                around("Screw", 8, 0.425, Vector3.new(0.05, 0.05, 0.02), -1.065, Color3.fromRGB(170, 174, 182), nil, nil, cy)
                -- tay cầm: thanh nắm + 2 trụ đỡ, chừa khe cho ngón tay
                block("GripBar", Vector3.new(0.17, 0.17, 0.86), CFrame.new(0, 0, 0), BODY, "body")
                block("GripPad", Vector3.new(0.19, 0.19, 0.46), CFrame.new(0, 0, 0.05), GRIP, "grip")
                block("PostFront", Vector3.new(0.17, 0.3, 0.17), CFrame.new(0, -0.09, -0.48), BODY, "body")
                block("PostBack", Vector3.new(0.17, 0.3, 0.17), CFrame.new(0, -0.09, 0.34), BODY, "body")
                for i, x in ipairs({-0.325, 0.325}) do
                    block("Side" .. i, Vector3.new(0.03, 0.12, 0.7), CFrame.new(x, cy, -0.2), GRIP, "grip")
                end
                switchY, glassDia, lensY, previewY, previewDist = 0.1, 0.72, cy, -0.32, 4.3
            else -- classic
                tube("Body", 0.05, 1.25, 0.32, BODY, "body")
                for i = 0, 4 do tube("Grip" .. i, 0.02 + i * 0.11, 0.05, 0.35, GRIP, "grip", plastic) end
                tube("Tail", 0.74, 0.16, 0.37, GRIP, "grip")
                tube("TailRing", 0.64, 0.05, 0.38, RING, "ring")
                tube("NeckRing", -0.57, 0.05, 0.39, RING, "ring")
                tube("Neck", -0.66, 0.14, 0.42, BODY, "body")
                tube("Head", -0.86, 0.3, 0.55, HEAD, "head")
                tube("Bezel", -1.04, 0.08, 0.6, RING, "ring")
                around("Ridge", 12, 0.275, Vector3.new(0.035, 0.025, 0.2), -0.86, GRIP, "grip")
                tube("HeadLine", -0.73, 0.025, 0.565, RING, "ring")
                tube("BodyLine", -0.14, 0.03, 0.335, RING, "ring")
                tube("TailButton", 0.85, 0.06, 0.2, RING, "ring")
                block("Clip", Vector3.new(0.035, 0.07, 0.56), CFrame.new(0.2, 0, 0.3), RING, "ring", Enum.Material.Metal)
                block("ClipBase", Vector3.new(0.06, 0.08, 0.07), CFrame.new(0.18, 0, 0.55), RING, "ring", Enum.Material.Metal)
                loop(0.84, -0.12)
            end
            tube("Reflector", -1.078, 0.01, glassDia, Color3.fromRGB(196, 202, 212), nil, Enum.Material.Metal, lensY)
            tube("ReflectorIn", -1.081, 0.01, glassDia * 0.62, Color3.fromRGB(120, 126, 138), nil, Enum.Material.Metal, lensY)
            tube("Led", -1.086, 0.008, glassDia * 0.22, Color3.fromRGB(255, 226, 120), nil, plastic, lensY)
            tube("Glass", -1.092, 0.004, glassDia, Color3.fromRGB(200, 225, 245), nil, Enum.Material.Glass, lensY).Transparency = 0.7
            local lens = tube("Lens", -1.1, 0.012, glassDia - 0.06, LIGHT, "light", Enum.Material.Neon, lensY)
            lens.Transparency = 1
            block("SwitchBase", Vector3.new(0.13, 0.05, 0.28), CFrame.new(0, switchY, -0.3), Color3.fromRGB(16, 17, 20))
            local knob = part("Switch", Vector3.new(0.09, 0.07, 0.12), RED, Enum.Material.Neon)
            local knobWeld = weld(knob, CFrame.new(0, switchY + 0.03, -0.24))
            return {handle = handle, lens = lens, knob = knob, knobWeld = knobWeld, knobY = switchY + 0.03, previewY = previewY, previewDist = previewDist}
        end

        local function buildTool()
            local tool = Instance.new("Tool")
            tool.Name, tool.ToolTip, tool.CanBeDropped, tool.RequiresHandle = "Đèn pin", "Đèn pin", false, true
            local api = getgenv().YDI_BtnImg
            local ok, icon = pcall(function() return api.asset("@flash") end)
            if ok and icon then tool.TextureId = icon end
            WARM = colorOf("light")
            return tool, buildModel(tool)
        end

        local function gripWeld()
            local char = plr.Character
            local arm = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
            if not arm or not FL.model then return nil, arm end
            for _, w in ipairs(arm:GetChildren()) do
                if w:IsA("Weld") and w.Part1 == FL.model.handle then return w, arm end
            end
            return nil, arm
        end

        local function animate(on)
            local m = FL.model
            if not m then return end
            local quick = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            m.knob.Color = on and GREEN or RED
            TweenService:Create(m.knobWeld, quick, {C0 = CFrame.new(0, on and m.knobY - 0.01 or m.knobY, on and -0.36 or -0.24)}):Play()
            TweenService:Create(m.lens, TweenInfo.new(on and 0.12 or 0.3), {Transparency = on and 0 or 1}):Play()
            playClick(on and "on" or "off")
        end

        function FL.paint()
            if FL.btn then
                FL.btn.BackgroundTransparency = FL.on and fillOn() or fillOff()
                FL.btn:SetAttribute("YDIOn", FL.on == true)
                local pct = math.ceil((FL.charge[skinNow()[1]] or 1) * 100)
                FL.btn.Text = (FL.on and "TẮT\nĐÈN" or "BẬT\nĐÈN") .. (pct < 100 and ("\n" .. pct .. "%") or "")
            end
        end

        local function clearLights()
            for _, p in ipairs(FL.parts) do p:Destroy() end
            FL.parts = {}
        end
        local function segment(i)
            local p = FL.parts[i]
            if p and p.Parent then return p end
            if p then p:Destroy() end
            p = Instance.new("Part")
            p.Name = "YDI_Flashlight"
            p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
            p.Transparency, p.Size = 1, Vector3.new(0.2, 0.2, 0.2)
            local l = Instance.new("SpotLight")
            l.Name, l.Face, l.Color = "Light", Enum.NormalId.Front, WARM
            l.Parent = p
            p.Parent = workspace.CurrentCamera
            FL.parts[i] = p
            return p
        end

        -- ánh sáng kiểu game kinh dị: tâm sáng gắt + viền tối mềm + vệt sáng mờ trong không khí, đèn lắc nhẹ theo tay
        local function beamOf(p)
            local b = p:FindFirstChild("Shaft")
            if b then return b end
            local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
            a0.Parent, a1.Parent, a1.Name = p, p, "End"
            b = Instance.new("Beam")
            b.Name, b.Attachment0, b.Attachment1 = "Shaft", a0, a1
            b.Color, b.LightEmission, b.LightInfluence, b.FaceCamera = ColorSequence.new(WARM), 1, 0, true
            b.Segments, b.Width0 = 20, 0.35
            b.Parent = p
            return b
        end
        local function place(i, from, dir, angle, range, brightness, shadows)
            local p = segment(i)
            p.CFrame = CFrame.lookAt(from, from + dir)
            local l = p.Light
            l.Enabled, l.Shadows = brightness > 0, shadows
            l.Angle, l.Range, l.Brightness = angle, range, brightness
            return p
        end

        local function update(dt)
            if FL.on then
                FL.power = math.min(1, FL.power + dt * 7)
            else
                FL.power = math.max(0, FL.power - dt * 9)
                if FL.power <= 0 then
                    clearLights()
                    FL.dir = nil
                    RunService:UnbindFromRenderStep("YDIFlashlight")
                    return
                end
            end
            local now = os.clock()
            if FL.on then -- hao pin
                local id = skinNow()[1]
                local left = math.max(0, (FL.charge[id] or 1) - dt / (FL.stats(skinNow()).mins * 60))
                FL.charge[id] = left
                if left <= 0 then
                    FL.recharge[id] = math.random(40, 60)
                    FL.set(false)
                    FL.emptySound()
                    pcall(getgenv().Notify, {Title = "Đèn pin", Content = "Hết pin! Sạc đầy sau " .. FL.recharge[id] .. " giây.", Duration = 4})
                end
            end
            local t = now - FL.since
            local power = FL.power * (1 + math.noise(now * 7, 0.5) * 0.06) -- rung sáng rất nhẹ
            if FL.on and t > 0.06 and t < 0.11 then power = power * 0.2 end

            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then clearLights() return end
            local look = root.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            look = flat.Magnitude > 0.01 and flat.Unit or look
            local fp = FL.fp == true
            local lookDown = false
            if fp then -- góc nhìn 1: ngước lên thì chiếu theo, cúi xuống thì giữ tia ngang phía trước
                local c = workspace.CurrentCamera.CFrame.LookVector
                if c.Y >= 0 then
                    look = c
                else
                    lookDown = true
                    local f = Vector3.new(c.X, 0, c.Z)
                    look = f.Magnitude > 0.01 and f.Unit or look
                    if FL.dir and FL.dir.Y < 0 then FL.dir = Vector3.new(FL.dir.X, 0, FL.dir.Z) end
                end
            end
            -- tia sáng đuổi theo hướng mặt có độ trễ và nhún theo bước chân
            FL.dir = FL.dir and FL.dir:Lerp(look, 1 - math.exp(-dt * (fp and 18 or 11))) or look
            if FL.dir.Magnitude < 0.05 then FL.dir = look end
            local move = math.clamp(root.AssemblyLinearVelocity.Magnitude / 16, 0, 1)
            local side = Vector3.new(-look.Z, 0, look.X)
            local dir = (FL.dir.Unit + side * math.sin(now * 5) * 0.025 * move
                + Vector3.new(0, (fp and 0 or -0.07) + math.sin(now * 10) * 0.018 * move, 0)).Unit
            -- phát ra từ đầu đèn trên tay
            local m = FL.model
            local head = char:FindFirstChild("Head")
            local origin = FL.viewLens or m and (m.lens.Position + look * 0.2) or ((head and head.Position or root.Position) + look * 1.3)

            -- tia sáng luôn đi ra từ mặt kính của cây đèn đang thấy
            if fp and m and not FL.viewLens then -- đang cầm trên tay thật: chiếu theo đúng hướng đầu đèn
                local axis = m.handle.CFrame.LookVector
                local flat = Vector3.new(axis.X, 0, axis.Z)
                if flat.Magnitude > 0.3 then
                    dir = Vector3.new(axis.X, math.max(axis.Y, 0), axis.Z).Unit
                elseif lookDown then
                    dir = Vector3.new(dir.X, math.max(dir.Y, 0), dir.Z).Unit
                end
                origin = m.lens.Position + dir * 0.05
            elseif fp and FL.viewLens and FL.viewDir then -- tay giơ lên: tia đi thẳng theo thân đèn, không lắc lệch
                dir = FL.viewDir
                origin = FL.viewLens + dir * 0.05
            end
            local st = FL.stats(skinNow())
            local bright = st.bright / 10 * power
            local width, range = st.width, st.range
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {char, workspace.CurrentCamera}
            local hit = workspace:Raycast(origin, dir * range, params)
            local dist = hit and (hit.Position - origin).Magnitude or range
            local near = math.min(range, SEG)

            local hot = place(1, origin, dir, math.max(width * 0.42, 8), near, bright * 1.1, true)
            place(2, origin, dir, math.min(width * 1.15, 160), near * 0.75, bright * 0.35, true)
            -- chỗ tia rọi tới ở xa: một đèn phụ đặt gần mục tiêu, càng xa càng yếu
            local far = dist > SEG * 0.8 and bright * 0.7 * math.clamp(1 - (dist - SEG) / 800, 0.3, 1) or 0
            local spot = origin + dir * dist
            local from = spot - dir * 45 -- nằm trên đúng trục tia từ đèn
            place(3, from, (spot - from).Unit, math.clamp(width * 0.55, 20, 80), SEG, far, false)
            -- quầng hắt nhẹ quanh đầu đèn
            local glow = hot:FindFirstChild("Glow")
            if not glow then
                glow = Instance.new("PointLight")
                glow.Name, glow.Color, glow.Shadows = "Glow", WARM, false
                glow.Parent = hot
            end
            glow.Range, glow.Brightness = 9, 0.5 * power
            -- vệt sáng nhìn thấy trong không khí
            local len = math.min(dist, 26)
            local shaft = beamOf(hot)
            hot.End.Position = Vector3.new(0, 0, -len)
            shaft.Width1 = math.min(2 * len * math.tan(math.rad(width * 0.21)), 10)
            local faint = 1 - 0.13 * math.clamp(power, 0, 1)
            shaft.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, faint), NumberSequenceKeypoint.new(0.5, 1 - (1 - faint) * 0.5),
                NumberSequenceKeypoint.new(1, 1),
            })
        end

        function FL.set(on)
            on = on and FL.equipped or false
            if FL.on == on then return end
            local wait = FL.recharge[skinNow()[1]]
            if on and (wait or (FL.charge[skinNow()[1]] or 1) <= 0.01) then
                FL.emptySound()
                local secs = wait and math.ceil((1 - (FL.charge[skinNow()[1]] or 0)) * wait) or 0
                pcall(getgenv().Notify, {Title = "Đèn pin", Content = "Đang sạc pin, còn " .. secs .. " giây.", Duration = 3})
                return
            end
            FL.on = on
            FL.since = os.clock()
            FL.paint()
            animate(on)
            if on then
                RunService:UnbindFromRenderStep("YDIFlashlight")
                RunService:BindToRenderStep("YDIFlashlight", Enum.RenderPriority.Camera.Value + 3, function(dt)
                    if not gui.Parent then FL.destroy() return end
                    update(dt)
                end)
            end
        end

        -- động tác bật / tắt: tay trái đưa sang bấm vào đèn, tay cầm đèn lún xuống một chút rồi trả về
        local function findJoint(char, a, b)
            for _, d in ipairs(char:GetDescendants()) do
                if (d.Name == a or d.Name == b) and (d:IsA("Motor6D") or d.ClassName == "AnimationConstraint") then return d end
            end
        end
        local function jointRot(j)
            local c = j:IsA("Motor6D") and j.C0 or j.Attachment0.CFrame
            return c - c.Position
        end
        local function ease(a, b, t) -- 0 -> 1 rất mượt (tốc độ và gia tốc đều bằng 0 ở hai đầu)
            local k = math.clamp((t - a) / (b - a), 0, 1)
            return k * k * k * (k * (k * 6 - 15) + 10)
        end
        local pressConn, pressJoints
        local function stopPress()
            if pressConn then pressConn:Disconnect(); pressConn = nil end
            for _, j in ipairs(pressJoints or {}) do
                if j.Parent then j.Transform = CFrame.new() end
            end
            pressJoints, FL.busy = nil, false
        end
        function FL.press()
            if FL.busy or not FL.equipped then return end
            local char = plr.Character
            if not char then return end
            local target = not FL.on
            local left = findJoint(char, "LeftShoulder", "Left Shoulder")
            local right = findJoint(char, "RightShoulder", "Right Shoulder")
            if not (left and right) then FL.set(target) return end
            -- đang giơ tay thật khi ngước lên: phần giơ tay tự làm động tác bấm, tránh 2 nơi cùng chỉnh khớp
            if FL.realArm then FL.pressAt = os.clock() FL.set(target) return end
            local elbow = findJoint(char, "LeftElbow", "LeftElbow") -- chỉ R15 có khuỷu tay
            FL.busy, pressJoints = true, {left, right, elbow}
            FL.pressAt = os.clock()
            local start, done = os.clock(), false
            local base, written
            pressConn = RunService.Stepped:Connect(function()
                local t = os.clock() - start
                if t >= 0.95 or not FL.equipped or not char.Parent then stopPress() return end
                local reach = ease(0, 0.36, t) * (1 - ease(0.48, 0.95, t))
                local push = ease(0.28, 0.4, t) * (1 - ease(0.4, 0.55, t))
                local dip = ease(0.3, 0.44, t) * (1 - ease(0.44, 0.82, t))
                local r = jointRot(left)
                local goal = r:Inverse() * CFrame.Angles(math.rad(76 + push * 6), 0, math.rad(56 + push * 5)) * r
                left.Transform = left.Transform:Lerp(goal, reach)
                if elbow then
                    local e = jointRot(elbow)
                    elbow.Transform = elbow.Transform:Lerp(e:Inverse() * CFrame.Angles(math.rad(28 - push * 14), 0, 0) * e, reach)
                end
                if right.Transform ~= written then base = right.Transform end
                local q = jointRot(right)
                right.Transform = q:Inverse() * CFrame.Angles(math.rad(-17 * dip), math.rad(28 * reach), 0) * q * base
                written = right.Transform
                if not done and t >= 0.39 then
                    done = true
                    FL.set(target)
                end
            end)
        end

        local view -- {parts = {{part, src, weld}}, sleeve, hand, left, leftSleeve}
        -- ẩn tay thật + đèn thật bằng Transparency (có game tự đặt lại LocalTransparencyModifier nên bị hiện 2 cái)
        local hidden = {} -- [phần] = độ trong suốt gốc
        local function hide(p)
            if hidden[p] == nil then hidden[p] = p.Transparency end
            p.Transparency, p.LocalTransparencyModifier = 1, 1
        end
        local ARMS = {RightUpperArm = true, RightLowerArm = true, RightHand = true, ["Right Arm"] = true,
            LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, ["Left Arm"] = true}
        local function hideReal()
            for _, d in ipairs(FL.tool:GetDescendants()) do
                if d:IsA("BasePart") then hide(d) end
            end
            for _, c in ipairs(plr.Character:GetChildren()) do
                local used = view and ((view.right.real and c == view.right.real) or (view.left.real and c == view.left.real))
                if used then
                    c.LocalTransparencyModifier = 0
                elseif c:IsA("BasePart") and ARMS[c.Name] then
                    hide(c)
                elseif c:IsA("Accessory") then -- phụ kiện đeo trên tay và quần áo 3D
                    local h = c:FindFirstChild("Handle")
                    if h then
                        local w = h:FindFirstChildOfClass("Weld")
                        local onArm = w and w.Part1 and ARMS[w.Part1.Name]
                        if onArm and view.left.real and w.Part1 == view.left.real then
                            h.LocalTransparencyModifier = 0
                        elseif onArm or h:FindFirstChildOfClass("WrapLayer") then
                            hide(h)
                        end
                    end
                end
            end
        end
        -- xoay đèn đang vẽ cho đầu đèn chĩa thẳng tới giữa màn hình (giữ nguyên chỗ nắm)
        local function aimAhead(handle)
            local cam = workspace.CurrentCamera
            local target = cam.CFrame.Position + cam.CFrame.LookVector * 60
            return CFrame.lookAt(handle.Position, target, cam.CFrame.UpVector)
        end
        -- ghi lại đầu đèn và hướng thân đèn để tia sáng đi thẳng ra từ đó
        local function setLens(handle)
            FL.viewLens = (handle * CFrame.new(0, 0, -1.25)).Position
            FL.viewDir = handle.LookVector
        end
        local function clearView()
            if view then
                if view.conn then view.conn:Disconnect() end
                for _, a in ipairs({view.right, view.left}) do
                    if a.joint then a.joint.Transform = CFrame.new() end
                end
                view.folder:Destroy(); view = nil; FL.realArm = nil
            end
            FL.viewLens, FL.viewDir = nil, nil
            for p, old in pairs(hidden) do
                p.Transparency, p.LocalTransparencyModifier = old, 0
                if p.Name == "Lens" then p.Transparency = FL.on and 0 or 1 end
            end
            hidden = {}
        end
        local function buildView()
            local folder = Instance.new("Folder")
            folder.Name = "YDI_FlashView"
            view = {folder = folder, parts = {}}
            for _, src in ipairs(FL.tool:GetChildren()) do
                local w = src:IsA("BasePart") and src.Name ~= "Handle" and src:FindFirstChildOfClass("Weld")
                if w then
                    local p = src:Clone()
                    p:ClearAllChildren()
                    p.Anchored, p.LocalTransparencyModifier = true, 0
                    p.Parent = folder
                    view.parts[#view.parts + 1] = {p, src, w}
                end
            end
            -- tay: chép đúng cánh tay đang dùng của nhân vật (hình dạng, da, áo)
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local model = Instance.new("Model")
            model.Name = "Arms"
            local dummy = Instance.new("Humanoid") -- có Humanoid thì áo mới hiện lên tay
            dummy.RigType = hum and hum.RigType or Enum.HumanoidRigType.R15
            dummy.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            dummy.RequiresNeck, dummy.BreakJointsOnDeath = false, false
            pcall(function() dummy.EvaluateStateMachine = false end)
            dummy.Parent = model
            local function copy(src)
                local was = src.Archivable
                src.Archivable = true
                local c = src:Clone()
                src.Archivable = was
                return c
            end
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA("Shirt") or c:IsA("BodyColors") or c:IsA("CharacterMesh") then copy(c).Parent = model end
            end
            -- cánh tay: bàn tay chép của nhân vật, phần còn lại là một khối liền nên không bao giờ bị hở
            local function rodPart(shape, color)
                local p = Instance.new("Part")
                p.Name, p.Shape, p.Color, p.Material = "Forearm", shape, color, Enum.Material.SmoothPlastic
                p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
                p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
                p.CFrame = CFrame.new(0, -10000, 0)
                p.Parent = folder
                return p
            end
            local function arm(side)
                local r6 = char:FindFirstChild(side .. " Arm")
                local src = r6 or char:FindFirstChild(side .. "Hand")
                local color = src and src.Color or Color3.fromRGB(234, 184, 146)
                local a = {dia = r6 and 0.85 or 0.68, r6 = r6 ~= nil} -- độ mập cánh tay: R6 / R15
                if src then
                    local p = copy(src)
                    for _, d in ipairs(p:GetChildren()) do
                        if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer")
                            or d:IsA("Sound") then d:Destroy() end
                    end
                    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
                    -- R6: chép nguyên cánh tay thật (giữ áo, da), chiều dài chỉnh trong setHand
                    p.Size = r6 and Vector3.new(a.dia, 2, a.dia) or p.Size
                    p.Transparency, p.LocalTransparencyModifier = hidden[src] or src.Transparency, 0
                    p.CFrame = CFrame.new(0, -10000, 0)
                    p.Parent = model
                    a.hand = p
                end
                -- R15: chép đủ cẳng tay + bắp tay thật (đúng lưới Woman, da, áo)
                if a.hand and not r6 then
                    for key, limb in pairs({lower = "LowerArm", upper = "UpperArm"}) do
                        local from = char:FindFirstChild(side .. limb)
                        if from then
                            local q = copy(from)
                            for _, d in ipairs(q:GetChildren()) do
                                if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint")
                                    or d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
                            end
                            q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.CastShadow = true, false, false, false, false
                            q.Transparency, q.LocalTransparencyModifier = hidden[from] or from.Transparency, 0
                            q.CFrame = CFrame.new(0, -10000, 0)
                            q.Parent = model
                            a[key] = q
                        end
                    end
                end
                a.rod = rodPart(Enum.PartType.Cylinder, color)
                a.wrist = rodPart(Enum.PartType.Ball, color)
                a.wrist.Size = Vector3.new(a.dia, a.dia, a.dia)
                return a
            end
            view.right, view.left = arm("Right"), arm("Left")
            view.extras = {}
            for _, side in ipairs({"Right", "Left"}) do
                local r6Arm = char:FindFirstChild(side .. " Arm")
                for _, c in ipairs(r6Arm and char:GetChildren() or {}) do
                    local h = c:IsA("Accessory") and c:FindFirstChild("Handle")
                    local w = h and h:FindFirstChildOfClass("Weld")
                    if w and (w.Part1 == r6Arm or w.Part0 == r6Arm) then
                        local q = copy(h)
                        for _, d in ipairs(q:GetChildren()) do
                            if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint")
                                or d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
                        end
                        q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.CastShadow = true, false, false, false, false
                        q.Transparency, q.LocalTransparencyModifier = h.Transparency, 0
                        q.CFrame = CFrame.new(0, -10000, 0)
                        q.Parent = folder
                        view.extras[#view.extras + 1] = {q, r6Arm.CFrame:ToObjectSpace(h.CFrame), side}
                    end
                end
            end
            FL.realArm = view.right.real ~= nil or view.left.real ~= nil
            view.r15 = dummy.RigType == Enum.HumanoidRigType.R15
            model.Parent = folder
            folder.Parent = workspace.CurrentCamera
            -- đặt khớp vai sau khi hoạt ảnh chạy, nếu không sẽ bị ghi đè
            local v = view
            v.conn = RunService.Stepped:Connect(function()
                local cam = workspace.CurrentCamera
                for _, a in ipairs({v.right, v.left}) do
                    local j = a.joint
                    if a.rel and j.Parent and j.Part0 then
                        j.Transform = j.C0:Inverse() * j.Part0.CFrame:Inverse() * (cam.CFrame * a.rel) * j.C1
                    end
                end
            end)
        end
        -- grip: chỗ bàn tay nắm (nil = cất đi); side: 1 = tay phải, -1 = tay trái
        -- cuối cánh tay luôn đặt DƯỚI mép màn hình (tính theo góc nhìn thật) nên tay không bị cụt
        local function setHand(a, grip, side)
            if a.real then
                if not grip then
                    if a.rel then a.rel = nil; a.joint.Transform = CFrame.new() end
                    return
                end
                local cam = workspace.CurrentCamera
                local from = (grip * CFrame.new(0.12 * side, -0.42, 0.12)).Position
                local z = math.max(-cam.CFrame:PointToObjectSpace(from).Z * 0.75, 0.8)
                local tall = math.tan(math.rad(cam.FieldOfView / 2)) * z
                local wide = tall * cam.ViewportSize.X / cam.ViewportSize.Y
                local low = cam.CFrame:PointToWorldSpace(Vector3.new(0.78 * side * wide, -1.7 * tall, -z))
                local up = (low - from).Unit
                local right = grip.RightVector - up * grip.RightVector:Dot(up)
                right = right.Magnitude > 0.01 and right.Unit or grip.UpVector
                local center = from + up * (a.real.Size.Y / 2 - 0.1)
                a.rel = cam.CFrame:ToObjectSpace(CFrame.fromMatrix(center, right, up))
                a.real.Transparency, a.real.LocalTransparencyModifier = hidden[a.real] or a.real.Transparency, 0
                return
            end
            if not grip then
                local far = CFrame.new(0, -10000, 0)
                a.rod.CFrame, a.wrist.CFrame = far, far
                if a.hand then a.hand.CFrame = far end
                if a.lower then a.lower.CFrame = far end
                if a.upper then a.upper.CFrame = far end
                return
            end
            local cam = workspace.CurrentCamera
            local from = (grip * CFrame.new(0.04 * side, -0.14, 0.12)).Position
            local depth = math.max(-cam.CFrame:PointToObjectSpace(from).Z * 0.75, 0.8)
            local tall = math.tan(math.rad(cam.FieldOfView / 2)) * depth
            local wide = tall * cam.ViewportSize.X / cam.ViewportSize.Y
            local elbow = cam.CFrame:PointToWorldSpace(Vector3.new(0.78 * side * wide, -1.7 * tall, -depth))
            local len = (elbow - from).Magnitude
            a.rod.Size = Vector3.new(len, a.dia, a.dia)
            a.rod.CFrame = CFrame.lookAt((from + elbow) / 2, elbow) * CFrame.Angles(0, math.pi / 2, 0)
            a.wrist.CFrame = CFrame.new(from)
            if a.r6 then -- R6: cánh tay thật thay cho khối trụ
                local far = CFrame.new(0, -10000, 0)
                a.rod.CFrame, a.wrist.CFrame = far, far
            end
            if a.hand then
                local up = (elbow - from).Unit
                local right = grip.RightVector - up * grip.RightVector:Dot(up)
                right = right.Magnitude > 0.01 and right.Unit or grip.UpVector
                if a.r6 then
                    a.hand.Size = Vector3.new(a.dia, len, a.dia)
                    a.hand.CFrame = CFrame.fromMatrix((from + elbow) / 2, right, up)
                else
                    a.hand.CFrame = CFrame.fromMatrix(from, right, up)
                end
                if a.lower and a.upper then
                    -- nối bàn tay -> cẳng tay -> bắp tay đúng điểm khớp như trên nhân vật
                    local function att(p, name, y)
                        local x = p:FindFirstChild(name)
                        return x and x.Position or Vector3.new(0, p.Size.Y * y, 0)
                    end
                    local n = side > 0 and "Right" or "Left"
                    local rot = a.hand.CFrame - a.hand.CFrame.Position
                    local wrist = a.hand.CFrame * att(a.hand, n .. "WristRigAttachment", 0.5)
                    a.lower.CFrame = rot + (wrist - rot * att(a.lower, n .. "WristRigAttachment", -0.5))
                    local bend = a.lower.CFrame * att(a.lower, n .. "ElbowRigAttachment", 0.5)
                    a.upper.CFrame = rot + (bend - rot * att(a.upper, n .. "ElbowRigAttachment", -0.25))
                    local far = CFrame.new(0, -10000, 0)
                    a.rod.CFrame, a.wrist.CFrame = far, far -- bỏ khối tròn
                end
            end
        end
        local function firstPerson()
            local cam, char = workspace.CurrentCamera, plr.Character
            local head = char and char:FindFirstChild("Head")
            return not fc.on and cam and head and (cam.CFrame.Position - head.Position).Magnitude < 1.6
        end
        local raised = false -- đang ngước lên: dùng tay vẽ riêng
        -- R6: ghi lại đúng hình tay + đèn đang thấy khi nhìn trước (hơi chúi ~18°) để giữ nguyên khi ngước lên
        local r6Shot, r6Char
        local function rememberR6(pitch)
            local char = plr.Character
            if char ~= r6Char then r6Char, r6Shot = char, nil end
            if pitch < -24 or pitch > -12 then return end
            local err = math.abs(pitch + 18)
            if r6Shot and err > r6Shot.err + 1 then return end -- giữ lần ghi gần 18° nhất cho ổn định
            if FL.busy or (FL.pressAt and os.clock() - FL.pressAt < 1.2) then return end
            local arm = char and char:FindFirstChild("Right Arm")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local handle = FL.model and FL.model.handle
            if not (arm and root and handle) then return end
            if root.CFrame:ToObjectSpace(arm.CFrame).UpVector.Z < 0.5 then return end -- tay chưa giơ ra trước
            if (handle.Position - arm.Position).Magnitude > 3 then return end -- đèn chưa gắn vào tay
            r6Shot = {err = err, body = root.CFrame:ToObjectSpace(arm.CFrame), arm = workspace.CurrentCamera.CFrame:ToObjectSpace(arm.CFrame),
                grip = arm.CFrame:ToObjectSpace(handle.CFrame)}
        end
        local function updateView(dt)
            FL.fp = FL.equipped and FL.tool ~= nil and FL.model ~= nil and firstPerson() or false
            local cam = workspace.CurrentCamera
            -- nhìn ngang / cúi: giữ nguyên tay gốc; ngước lên (tay gốc ra khỏi màn hình): thay bằng tay giơ lên
            local pitch = cam and math.deg(math.asin(math.clamp(cam.CFrame.LookVector.Y, -1, 1))) or 0
            raised = FL.fp and pitch > (raised and 6 or 12)
            if not raised then
                if view then clearView() elseif FL.fp then rememberR6(pitch) end
                return
            end
            if not view or view.folder.Parent ~= cam then clearView(); buildView(); view.since = os.clock() end
            hideReal()
            local now = os.clock()
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            local move = root and math.clamp(root.AssemblyLinearVelocity.Magnitude / 16, 0, 1) or 0
            -- tay đuổi theo camera có độ trễ nhẹ nên xoay nhìn thấy mượt
            local rot = cam.CFrame - cam.CFrame.Position
            view.rot = view.rot and view.rot:Lerp(rot, 1 - math.exp(-dt * 18)) or rot
            local t = FL.pressAt and now - FL.pressAt or 9
            local function ease(a, b)
                local k = math.clamp((t - a) / (b - a), 0, 1)
                return k * k * k * (k * (k * 6 - 15) + 10)
            end
            local reach = ease(0, 0.36) * (1 - ease(0.48, 0.95))
            local dip = ease(0.3, 0.44) * (1 - ease(0.44, 0.82))
            local base = view.rot + cam.CFrame.Position
            local rise = math.clamp((now - view.since) / 0.28, 0, 1)
            rise = rise * rise * (3 - 2 * rise)
            base = base * CFrame.new(0, -1.1 * (1 - rise), 0) -- cánh tay giơ từ dưới lên
            -- R15 để xa mặt hơn cho giống R6
            local off = view.r15 and Vector3.new(1.05, -0.95, -2.5) or Vector3.new(0.9, -0.82, -2.0)
            -- R15: giữ đúng hướng cầm như lúc nhìn ngang, xoay cả tay + đèn theo góc ngước
            if root and view.right.hand and view.right.lower and view.right.upper then
                local char = plr.Character
                -- vị trí mắt so với thân: mọi phần được đặt lại theo camera quanh điểm này
                local eye = CFrame.new(root.CFrame:PointToObjectSpace(cam.CFrame.Position))
                local look = view.rot.LookVector
                local tilt = math.asin(math.clamp(look.Y, -1, 1))
                local aim = (view.rot + cam.CFrame.Position) * CFrame.Angles(-tilt * (1 - rise), 0, 0) -- giơ lên mượt
                local function follow(cf) return aim * eye:Inverse() * root.CFrame:ToObjectSpace(cf) end
                local function mirror(a, side, show)
                    for key, limb in pairs({hand = "Hand", lower = "LowerArm", upper = "UpperArm"}) do
                        local src = char:FindFirstChild(side .. limb)
                        if a[key] then
                            a[key].CFrame = show and src and follow(src.CFrame) or CFrame.new(0, -10000, 0)
                        end
                    end
                    a.rod.CFrame, a.wrist.CFrame = CFrame.new(0, -10000, 0), CFrame.new(0, -10000, 0)
                end
                mirror(view.right, "Right", true)
                mirror(view.left, "Left", reach > 0.02) -- tay trái chỉ hiện khi bấm công tắc
                local handle = aimAhead(follow(FL.model.handle.CFrame))
                for _, e in ipairs(view.parts) do
                    local p, src, w = e[1], e[2], e[3]
                    p.CFrame = handle * w.C0
                    p.Color = src.Color
                    p.Transparency = src.Name == "Lens" and (FL.on and 0 or 1) or hidden[src] or 0
                end
                setLens(handle)
                return
            end
            -- R6: giữ nguyên hình tay + đèn như lúc nhìn trước, dán theo màn hình
            local r6Arm = not view.r15 and plr.Character:FindFirstChild("Right Arm")
            local a = view.right
            if root and r6Arm and a.hand and FL.model then
                local shot = r6Shot
                if not shot then -- chưa kịp ghi: dựng theo dáng cầm chuẩn R6 nhìn chúi 18°
                    local eye = CFrame.new(root.CFrame:PointToObjectSpace(cam.CFrame.Position))
                    local body = CFrame.new(1.5, 0.5, -0.5) * CFrame.Angles(math.rad(90), 0, 0)
                    local w = gripWeld()
                    shot = {body = body, arm = CFrame.Angles(math.rad(18), 0, 0) * eye:Inverse() * body,
                        grip = w and w.C0 * w.C1:Inverse() or CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)}
                end
                local armCF = cam.CFrame
                    * CFrame.new(math.sin(now * 5) * 0.035 * move,
                        -1.1 * (1 - rise) - 0.16 * dip + math.abs(math.cos(now * 5)) * 0.04 * move + math.sin(now * 1.6) * 0.008, 0)
                    * shot.arm
                -- dời đèn và xoay đèn qua phải (chỉnh được trong Cài đặt)
                local function num(key, def, lim) return math.clamp(tonumber(Config[key]) or def, -lim, lim) end
                local held = armCF * shot.grip
                local handle = aimAhead(held) -- chĩa thẳng, rồi mới xoay thêm nếu người chơi chỉnh
                    * CFrame.Angles(0, -math.rad(num("FlashR6Turn", 0, 45)), 0)
                    * CFrame.new(num("FlashR6X", 0, 2), num("FlashR6Y", 0, 2), -num("FlashR6Z", 0, 2))
                a.hand.Size, a.hand.CFrame, a.hand.LocalTransparencyModifier = r6Arm.Size, armCF, 0
                a.rod.CFrame, a.wrist.CFrame = CFrame.new(0, -10000, 0), CFrame.new(0, -10000, 0)
                for _, e in ipairs(view.parts) do
                    local p, src, wd = e[1], e[2], e[3]
                    p.CFrame = handle * wd.C0
                    p.Color, p.LocalTransparencyModifier = src.Color, 0
                    p.Transparency = src.Name == "Lens" and (FL.on and 0 or 1) or hidden[src] or 0
                end
                -- tay trái: đưa lên bấm công tắc rồi hạ xuống
                local leftCF = CFrame.new(0, -10000, 0)
                local leftArm = plr.Character:FindFirstChild("Left Arm")
                local b = view.left
                if b.hand and leftArm then
                    if reach > 0.02 then
                        local tip = cam.CFrame:PointToObjectSpace((handle * CFrame.new(-0.15, 0.22, -0.3)).Position)
                        local dir = (tip - Vector3.new(-0.3, -1.5, -1.1)).Unit -- từ khuỷu tay (mép dưới màn hình) tới bàn tay
                        tip = (tip + Vector3.new(-0.6, -1.5, 0)):Lerp(tip, reach)
                        local up = -dir
                        local right = Vector3.new(1, 0, 0) - up * up.X
                        leftCF = cam.CFrame * CFrame.fromMatrix(tip - dir * (leftArm.Size.Y / 2), right.Unit, up)
                    end
                    b.hand.Size, b.hand.CFrame, b.hand.LocalTransparencyModifier = leftArm.Size, leftCF, 0
                    b.rod.CFrame, b.wrist.CFrame = CFrame.new(0, -10000, 0), CFrame.new(0, -10000, 0)
                end
                for _, e in ipairs(view.extras) do
                    e[1].CFrame = (e[3] == "Right" and armCF or leftCF) * e[2]
                    e[1].LocalTransparencyModifier = 0
                end
                setLens(handle)
                return
            end
            local hold = base * CFrame.new(off.X - 0.12 * reach + math.sin(now * 5) * 0.035 * move,
                off.Y - 0.16 * dip + math.abs(math.cos(now * 5)) * 0.04 * move + math.sin(now * 1.6) * 0.008,
                off.Z) * CFrame.Angles(math.rad(-7 * dip), math.rad(4 + 6 * reach), 0)
            hold = aimAhead(hold)
            for _, e in ipairs(view.parts) do
                local p, src, w = e[1], e[2], e[3]
                p.CFrame = hold * w.C0
                p.Color = src.Color
                p.Transparency = src.Name == "Lens" and (FL.on and 0 or 1) or hidden[src] or 0
            end
            setHand(view.right, hold, 1)
            -- tay trái chỉ xuất hiện khi bấm công tắc
            local away = base * CFrame.new(-1.6, -1.7, -1.1)
            local press = hold * CFrame.new(-0.28, 0.34, -0.3) * CFrame.Angles(0, math.rad(-35), math.rad(-25))
            -- chưa bấm thì cất tay trái xa khỏi tầm nhìn
            setHand(view.left, reach > 0.02 and away:Lerp(press, reach) or nil, -1)
            setLens(hold)
        end

        local function syncWaist()
            local W = getgenv().YDI_Waist
            if not W then return end
            local backpack = plr:FindFirstChildOfClass("Backpack")
            local show = not FL.dead and Config.FlashBtn == true and not getgenv().YDI_Blocked
                and FL.tool and backpack and FL.tool.Parent == backpack
            local sig = skinNow()[1]
            for _, role in ipairs({"body", "grip", "ring", "head", "light"}) do sig = sig .. colorOf(role):ToHex() end
            local k = 0.65 * math.clamp(tonumber(Config.FlashWaistSize) or 100, 50, 150) / 100
            W.set("flash", show and W.side("FlashWaist"), sig .. string.format("%.2f", k),
                CFrame.Angles(math.rad(-84), 0, 0), -- đầu đèn chúc xuống
                function(model)
                    local handle = buildModel(model).handle
                    for _, p in ipairs(model:GetDescendants()) do -- thu nhỏ cả cây đèn
                        if p:IsA("BasePart") then
                            p.Size = p.Size * k
                            local w = p ~= handle and p:FindFirstChildOfClass("Weld")
                            if w then w.C0 = w.C0.Rotation + w.C0.Position * k end
                        elseif p:IsA("SpecialMesh") then
                            p.Scale, p.Offset = p.Scale * k, p.Offset * k
                        end
                    end
                    return handle
                end)
        end

        -- lấy đèn treo ngoài ba lô: tay với ra sau rồi đưa lên và bật
        local function drawFromWaist()
            stopPress()
            local char = plr.Character
            local right = char and findJoint(char, "RightShoulder", "Right Shoulder")
            if not right then FL.set(true) return end
            local elbow = findJoint(char, "RightElbow", "RightElbow")
            FL.busy, pressJoints = true, {right, elbow}
            FL.pressAt = os.clock()
            local start = os.clock()
            local inward, reach = -6, -55
            pressConn = RunService.Stepped:Connect(function()
                local t = os.clock() - start
                if not FL.equipped or not char.Parent then stopPress() return end
                local back = 1 - ease(0.15, 0.65, t)
                local r = jointRot(right)
                right.Transform = right.Transform:Lerp(r:Inverse() * CFrame.Angles(math.rad(reach), 0, math.rad(-inward)) * r, back)
                if elbow then
                    local e = jointRot(elbow)
                    elbow.Transform = elbow.Transform:Lerp(e:Inverse() * CFrame.Angles(math.rad(20), 0, 0) * e, back)
                end
                if t >= 0.7 then
                    stopPress()
                    FL.set(true)
                end
            end)
        end

        local function removeTool()
            local W = getgenv().YDI_Waist
            if W then W.clear("flash") end
            clearView()
            RunService:UnbindFromRenderStep("YDIFlashView")
            stopPress()
            FL.equipped = false
            FL.set(false)
            if FL.tool then FL.tool:Destroy() end
            FL.tool, FL.model = nil, nil
        end
        function FL.destroy()
            FL.dead = true
            removeTool()
            RunService:UnbindFromRenderStep("YDIFlashlight")
            clearLights()
        end

        local function giveTool(backpack)
            removeTool()
            task.spawn(loadClicks)
            local tool, model = buildTool()
            FL.tool, FL.model = tool, model
            local ownWeld
            tool.Equipped:Connect(function()
                FL.equipped = true
                local W = getgenv().YDI_Waist
                local side = W and W.side("FlashWaist")
                local bag = getgenv().YDI_Bag
                if bag and bag.busy then
                    bag.after(function() if FL.equipped then FL.set(true) end end)
                elseif side then
                    W.clear("flash")
                    drawFromWaist()
                end
                RunService:UnbindFromRenderStep("YDIFlashView")
                RunService:BindToRenderStep("YDIFlashView", Enum.RenderPriority.Camera.Value + 2, function(dt)
                    if not gui.Parent then FL.destroy() return end
                    updateView(dt)
                end)
                task.delay(0.1, function()
                    -- một số game không tự gắn đồ tạo ở máy mình vào tay: tự gắn
                    if FL.tool ~= tool or not FL.equipped then return end
                    local w, arm = gripWeld()
                    if not w and arm then
                        local att = arm:FindFirstChild("RightGripAttachment")
                        ownWeld = Instance.new("Weld")
                        ownWeld.Name = "YDI_Grip"
                        ownWeld.Part0, ownWeld.Part1 = arm, model.handle
                        ownWeld.C0 = att and att.CFrame * CFrame.Angles(-math.pi / 2, 0, 0)
                            or CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
                        ownWeld.Parent = arm
                    end
                end)
            end)
            tool.Unequipped:Connect(function()
                stopPress()
                clearView()
                RunService:UnbindFromRenderStep("YDIFlashView")
                FL.set(false)
                FL.equipped = false
                if ownWeld then ownWeld:Destroy() ownWeld = nil end
                task.defer(function() pcall(syncWaist) end)
            end)
            tool.Parent = backpack
        end

        -- đổi skin: dựng lại đèn (đang cầm thì cầm lại luôn)
        FL.SKINS, FL.buildModel, FL.colorOf, FL.hexColor, FL.skinNow = SKINS, buildModel, colorOf, hexColor, skinNow
        function FL.recolor() -- đổi màu ngay trên đèn đang có
            WARM = colorOf("light")
            if FL.tool then
                for _, p in ipairs(FL.tool:GetChildren()) do
                    local role = p:IsA("BasePart") and p:GetAttribute("YDIRole")
                    if role then p.Color = colorOf(role) end
                end
            end
            clearLights()
        end
        function FL.setSkin(id)
            Config.FlashSkin, Config.FlashColors = id, nil
            pcall(SaveConfig)
            WARM = colorOf("light")
            local old = FL.tool
            local backpack = plr:FindFirstChildOfClass("Backpack")
            if old and backpack then
                local held = FL.equipped
                giveTool(backpack)
                clearLights()
                local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                if held and hum and FL.tool then hum:EquipTool(FL.tool) end
            end
        end

        -- đang bật chức năng thì luôn có đèn trong balo: vào lại game (chạy script) hoặc hồi sinh đều tự nhận
        task.spawn(function()
            local shown
            while getgenv().YDI_Flash == FL and not FL.dead and gui.Parent do
                local want = Config.FlashBtn == true and not getgenv().YDI_Blocked
                local backpack = plr:FindFirstChildOfClass("Backpack")
                local char = plr.Character
                local t = FL.tool
                local have = t and t.Parent and (t.Parent == backpack or t.Parent == char)
                if not want then
                    if t then removeTool() end
                elseif not have then
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if backpack and hum and hum.Health > 0 then pcall(giveTool, backpack) end
                end
                pcall(syncWaist)
                local dt = task.wait(0.5)
                -- đèn đang tắt thì tự sạc, đầy sau 90 giây
                local using = FL.on and skinNow()[1]
                for id, c in pairs(FL.charge) do
                    if id ~= using then
                        FL.charge[id] = math.min(1, c + dt / (FL.recharge[id] or 90))
                        if FL.charge[id] >= 1 then FL.recharge[id] = nil end
                    end
                end
                local pct = math.ceil((FL.charge[skinNow()[1]] or 1) * 100)
                if pct ~= shown then shown = pct FL.paint() end
            end
            if getgenv().YDI_Flash == FL then FL.destroy() end
        end)

        -- ===== âm thanh hết pin =====
        do
            local CLIP = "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76mDxNH//////Hc8Wu2uGE/UuQa3BNKaA2WjNI+WC7QrKAKJpEqzkKsrOeZES//7UsQdAwkRdR5AHTdBGy5kCAEm6gW6snXFlWTGNngOqn6ekIEA/oLEKykT/////T1MVP////57+3GS5OuiO5SJfCYSii4r4zSe6hIFg0KYMjDCK4OSkq08Ud02oopxNpwhKdJvDIX32/oVBgAAA///////3CzndrmdJmZnazt9XnrkTFlsXoRadgxbSrr7rTziCNZNsTMtz9LXL5z8y77TayXeu+mfgf4KhYnnHKq/ZQcjQ59jH/////+lP////MzMz3zCm6pPrVtKtQ6rsP7I//tSxDMDyIlzHGKBmsEaryOAA7Lo4F8NYWViQcevEHbkTbE65+KIFC+76znGHPjqsXNHCHkSLvT32iA1//////9AK1f//////Rv//////l+tJOI00jtlqUJERMhFLKrMlnRmnpcAoRAEDYGSXZZc2WcZwshPSauNLL2ntSjBamP0fFxwz///////OHQclkb/////+v//////18n4B4hXRlFFn5F68sYQoKbXQQMjwiIyc+fphXCWqWmdI0SRqKDzbxlBFBByNmmEt3WtT01gN///+1LES4NJGXsaIJU5ESuu40hQp1j/////QZP//////2///////tw8ZEQsRmkiVC6SjbJBrUD8LbIDrlhgSj4yBib5Oj9YNIwOQo4vPbOiuSkzJcp4vg4cMH8wdSJ//////6F///////f15pZV5JOL2RydtcFXs8GHLVWqxexpwaMJ2OXo3SthNNJoG4+tQZYU2HsXUlKyUntvMsZyveZRH/cqIAEZf//////RBv//////yPaWaGEhMouhb08WMyDAn2kKq6MzMYO0mTAkLhpEWf/7UsRfg0i9ex4giTkZKS+jCAE+6MQ2egzhIKVTRIianSJ8OZbUKwI49/YOKOP//////+Mz///////9q2b6tyhZW5DoiueQ2myt1ZtY4Csck9k3YL0t6rNUrFuOyUeUf4cXZ5MjhVZ1HpSe0SzdZ/FUGIfVuyA////4/T//////+Tf////6HGnkRYqFIPs9iARIUQrsLx+eTBcj4Vx8qDwUBQg3BiOAWFxEEBOQEEcE8TR0hMMPGA/HgtGkpqjw8WDy0vGQX/t///R6vJ5uXfSX//tSxHUDSNFzGCAJOQEdryKAAL8h///+mVPWZmvrWn/zo5n+TX9Zk4ygXVikQ4MMSCcBmQQgDiDRDARAWUQMVqSxGDqJgUCM6J2FwkoLEHrhgAgYjASML/g2gFwo2BAwKgSAYlFxCA4bgvE4Ta8TswhKKVHodxOkFLQxxnNVIEYI6FCjGEQI4WkZEcgc8+VXZS2IoZf///oLRT////WZqv///+b///////nf////5jzCCig0tLCkwYEwYFYkkxWeQLDovE4vKhodBUVhwhC4tAv/+1LEjAAKSXkUNAUAAlLBoUMBIAGRPOKkiZNihMSBuPnlCo0HBoPkyzEmKDwWYed9s7SFb//////8jf//////VY2kZJrEy2F2WCpOSxbVJi7Ny5OKhWQITjYmTAoSYgYUJypOByVKltHnIsQxV7TCF1kq0QxR+qpP//////8S////+ZnpXOJoDtPpeCchkg+IjKovVJJ8xY8P0JQlMi8eOFoA5gEgZn8TLTMWPCUVHGWYT7LZ+wXOtluyoHUSP////ON////////////1JUzFEv/7UsR2g8nldxIcA4ABEK9iQAEnILKBAH83LxqO1ImGZwhMTh7EqZolZGMVGqA4gshOEBOjclihQNnjEIYyjiBWPEuGbmpqiUymmXFImpJmCjEl/or//8z6PMzfyg3LP///9Z750w+dR/5xv5YIB/OFszIMRwh5EC+GryTG+HsgKHEKCMhZAOGHpCHADDDigzgAz4BUxbwgSAoQJFKYhdIaQYvDHAEDMyGDlk8KEFsJUgAxhESRNVYXSL4TSHqCcwyCHFg3jI0gJETdsP+KUDpQ//tSxIqDyM13FAAFmQFIr2JCgNAARdBsOFuyDiYiEhaIxP0////9dSX///6bGb////9C///////6/////9kZyg+MCgEKBMKhhQWhEi4KoyFJOXOI5UakRQiUKIaiyAREwaCLF4iScmOQoA8PigzKMYqCeTkxpUei8RIwFksNdX+i///////5////NaU1dhgFRHPs5lSs2fKI3lconj/M24CzhgUpbhJj4NeEaK+9ZZ9sLe9snlcdylWYvp9P6PK78PMzeJqf//////+f///zq0D/+1LEnAASthEEGAmAAUivYgOAoADDtqgOcVxwwJ+NEevrNENnkgYkalGjzwu1tRJko4I5s3uVypduOh9LFYojXHx7tU8W8FgZnN9Ecqr///////iCP///rnF2KG7bh6B2uagNbB/sCGIlDk5hgT6qUCROw4TrXRBybATzwm5LDBR5uPnsFTKxHs6EHayscI6I7A3K+RzjMCRYFYtpeb/yX////qS//////+z/////6bOTRpKAwYhhYDhHsaiUlMSodwXJAZA5CWCcCTFoW4bhwv/7UsSGA8iReQoAgfrBDy9hQBA/WDEMwuA2AjgcsAxgQ4nolxKk4tMikOIcYywpBwByh5CeF4yHiieOGRLDkGovjCj/LW/6KgAAAAGJE0iQAAAAP////997nJG3+mO8njoNCkPIfAxBF/i6JhIHwPY7wLjgKgQz0h9MiCXdnzSt72KEUtbQfh1c/wbDvP2xlS+zQ2uFVqaXNr7+/Q10KNKhtpHXmAbk06cVlrj2mcZKyEoXESxlbIZL2GnBW1p47BsapDtLi90RD6m/ras1E4cq//tSxJ+Dyk19BAEB+sGLryACgNAAv///////wSUTCf///////zCr//////9R0aDUiyDw2JHHf///////zTTTWlnUoBoOSwtUIRacAKDgbniMJgsXGpo1IFxwFQCRaJYRCINboPIYD4sUDQjGs7nEj1NOezW0HgfDpsUiSacdNHRqRFIPRsNgoKi1//18UyjYqpMtRDjaGZCy/Fc2zF8L6hBfSlgD9Ss5aqUvy4TgRaEAnkrFVkdm/WFcdqUZjnu9ixoerPm1niRn0rJeDU0V83//+1LEooATWgsjWAWACYq0YQOAcAHxvOpEOZj5QwYZQmAM5zYFkqiTOYpAYRfSREzaGN+EhXtjdChg0TSDVGiLEj1K40hKZzZUqnTFL89pKy0jeRXKlutCTz9lrGX/+3hU3Q/UQcQxdnUoV09N9DV4SUdqEK83DSPJMk4IUX5cj1BUgGo9AEkLion1sYhZlJdO8TtbRvv437stNxlbNuMAczMzMz1nr8Si0ztDJ6EpAeL4HW1Ni6CI6nrghFlpsklwAIjVmZ3GRJLNFyw+tbaz+P/7UsSBg8jFevoAAfPJIa8eAAA+eXJj2rWl39QAAq//8KNCV0d63K66tTA3S4i7l4nD+BfGTIulpWyK6fW219uFZTKLbcaTjCjbbjmNI6o+4MXP8GLjD7L2L7be7dJBEExx3////9J0SNDEIyAckDYUBYCBpo4HGUhQIF4gZhSBpiYbSUBxDkjMmqki86RiRUipFS6XcolVT/oqS/zIniaNxlSdSDZMQU1FMy4xMDCqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq//tSxJgDiEV45AAB88jjLxsIADJ4qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqgukm1VMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+1LEuIOITXy0QAHz4R2vjoBwUnlVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVBEhdFUxBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UsSjg8A4AgAMAAAgBYBAAPAABFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//tSxKODwDgCAAwAACAGAEAA8AAEVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+1LEoYPAAAAAAAAAIAAAAAAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UsShg8AAAAAAAAAgAAAAAAAABFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//tSxKGDwAAAAAAAACAAADSAAAAEVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+1LEoYPAAAGkAAAAIAAANIAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVA0xBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UsShg8AAAaQAAAAgAAA0gAAABFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVAiKVTEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//tSxKIDwAAAAAAAACAEAEAAIAAEVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+1LEowPALAIABgAAIAOAQABgAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UsShg8AAAAAAAAAgAAA0gAAABFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV"
            local snd
            local function load()
                if snd and snd.Parent then return snd end
                local ok, id = pcall(function()
                    local make = getcustomasset or getsynasset
                    local path = "YDI_flash_empty_v1.mp3"
                    if not isfile(path) then
                        local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                        local out, acc, bits = {}, 0, 0
                        for c in CLIP:gmatch("[%w%+/]") do
                            acc, bits = acc * 64 + abc:find(c, 1, true) - 1, bits + 6
                            if bits >= 8 then
                                bits = bits - 8
                                out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                                acc = acc % (2 ^ bits)
                            end
                        end
                        writefile(path, table.concat(out))
                    end
                    return make(path)
                end)
                snd = Instance.new("Sound")
                snd.Name, snd.SoundId = "YDI_FlashEmpty", ok and id or "rbxasset://sounds/clickfast.wav"
                snd.Parent = game:GetService("SoundService")
                return snd
            end
            function FL.emptySound()
                local vol = math.clamp((tonumber(Config.FlashVol) or 100) / 100, 0, 5)
                if vol <= 0 then return end
                pcall(function()
                    local s = load()
                    s.Volume = math.min(10, 2 * vol)
                    game:GetService("SoundService"):PlayLocalSound(s)
                end)
            end
            task.spawn(function() pcall(load) end)
        end

        -- ===== bảng hiển thị pin (góc dưới trái, kéo được khi bật "Di chuyển nút") =====
        do
            local old = gui:FindFirstChild("BatteryHud")
            if old then old:Destroy() end
            local box = Instance.new("TextButton")
            box.Name, box.Text, box.AutoButtonColor, box.Visible = "BatteryHud", "", false, false
            box.AnchorPoint, box.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(150, 46)
            box.Position = savedPos("BatteryHud", 0.12, 0.92)
            box.BackgroundColor3, box.BackgroundTransparency, box.BorderSizePixel = Color3.new(0, 0, 0), 0.4, 0
            box.Parent = gui
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
            local function frame(x, y, w, h, parent)
                local f = Instance.new("Frame")
                f.Position, f.Size, f.BorderSizePixel, f.Active = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 0, false
                f.Parent = parent or box
                Instance.new("UICorner", f).CornerRadius = UDim.new(0, 3)
                return f
            end
            local shell = frame(10, 12, 44, 22)
            shell.BackgroundTransparency = 1
            local edge = Instance.new("UIStroke")
            edge.Color, edge.Thickness, edge.Parent = Color3.new(1, 1, 1), 2, shell
            frame(56, 18, 4, 10).BackgroundColor3 = Color3.new(1, 1, 1)
            local fill = frame(2, 2, 40, 18, shell)
            local function label(y, size)
                local t = Instance.new("TextLabel")
                t.BackgroundTransparency, t.Position, t.Size = 1, UDim2.fromOffset(68, y), UDim2.fromOffset(78, 18)
                t.Font, t.TextSize, t.TextColor3 = Enum.Font.GothamBold, size, Color3.new(1, 1, 1)
                t.TextXAlignment, t.Parent = Enum.TextXAlignment.Left, box
                return t
            end
            local pctText, timeText = label(6, 16), label(24, 12)
            getgenv().YDI_CamTools.register("BatteryHud", box, "Pin đèn pin", 0.12, 0.92)
            function FL.hudRefresh(ed)
                box.Visible = Config.FlashBtn == true and (FL.equipped or FL.on or ed) == true
                if not box.Visible then return end
                local id = FL.skinNow()[1]
                local c = math.clamp(FL.charge[id] or 1, 0, 1)
                local wait = FL.recharge[id]
                fill.Size = UDim2.fromOffset(math.floor(40 * c + 0.5), 18)
                pctText.Text = math.ceil(c * 100) .. "%"
                if wait then
                    fill.BackgroundColor3 = Color3.fromRGB(70, 170, 255)
                    timeText.Text = "Sạc " .. math.ceil((1 - c) * wait) .. "s"
                else
                    fill.BackgroundColor3 = c > 0.5 and Color3.fromRGB(80, 210, 100) or c > 0.2 and Color3.fromRGB(250, 190, 40) or Color3.fromRGB(240, 60, 50)
                    local left = math.floor(c * FL.stats(FL.skinNow()).mins * 60)
                    timeText.Text = string.format("Còn %d:%02d", left // 60, left % 60)
                end
            end
        end

        FL.btn = makeTool("Flashlight", "BẬT\nĐÈN", 0.66, 0.46, {
            textSize = 12, keepFill = true,
            onTap = function() FL.press() end,
        })
    end

    -- ===== Ba lô đeo trên người: mô hình chi tiết, chỉnh màu từng phần, khung đồ, động tác lấy / cất đồ =====
    ;(function()
        if getgenv().YDI_Bag then pcall(getgenv().YDI_Bag.destroy) end
        local RunService = game:GetService("RunService")
        local UIS = game:GetService("UserInputService")
        local plr = game:GetService("Players").LocalPlayer
        local B = {busy = false}
        getgenv().YDI_Bag = B

        -- {id, tên, {thân, nắp, túi, dây đeo, khoá, viền}, chất liệu vải}
        B.STYLES = {
            {"classic", "Da cổ điển", {"A88B5F", "B39768", "9C7F54", "4A3020", "C9A24A", "5E3F28"}, Enum.Material.Fabric},
            {"leather", "Da nâu", {"4A3026", "543629", "432B22", "33221C", "9AA0A8", "2A1B16"}, Enum.Material.SmoothPlastic},
            {"white", "Trắng", {"E8E8EA", "F2F2F4", "DCDCE0", "CFCFD4", "7A7D84", "B8B9BF"}, Enum.Material.Fabric},
            {"tactical", "Đen chiến thuật", {"1E1F22", "252629", "191A1D", "0F1012", "55585E", "34363B"}, Enum.Material.Fabric},
        }
        B.PARTS = {{"body", "Thân"}, {"flap", "Nắp"}, {"pocket", "Túi"}, {"strap", "Dây đeo"}, {"buckle", "Khoá"}, {"trim", "Viền"}}
        local ROLE = {body = 1, flap = 2, pocket = 3, strap = 4, buckle = 5, trim = 6}

        function B.style()
            for _, s in ipairs(B.STYLES) do if s[1] == Config.BagStyle then return s end end
            return B.STYLES[1]
        end
        function B.hex(text)
            local h = tostring(text or ""):gsub("#", "")
            if #h ~= 6 or h:find("%X") then return nil end
            return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
        end
        function B.colorOf(role, style)
            local custom = not style and type(Config.BagColors) == "table" and Config.BagColors[role]
            return (custom and B.hex(custom)) or B.hex((style or B.style())[3][ROLE[role]])
        end
        local function num(key, def, lo, hi) return math.clamp(tonumber(Config[key]) or def, lo, hi) end

        -- dựng ba lô vào model; gốc = tâm thân người (2 x 2 x 1), +Z là phía sau lưng
        -- trả về: handle (phần gốc), lid (các phần của nắp để mở ra)
        function B.build(model, style, straps)
            local s = style or B.style()
            local k = style and 1 or num("BagSize", 100, 60, 220) / 100
            local fabric = s[4]
            local function col(role) return B.colorOf(role, style) end
            local function raw(name, size, color, material, shape)
                local p = Instance.new("Part")
                p.Name, p.Size, p.Color, p.Material = name, size, color, material
                if shape then p.Shape = shape end
                p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
                p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
                return p
            end
            local handle = raw("Handle", Vector3.new(0.2, 0.2, 0.2), Color3.new(), Enum.Material.Plastic)
            handle.Transparency = 1
            handle.Parent = model
            local lid, group = {}, nil
            local function add(p, offset)
                local w = Instance.new("Weld")
                w.Part0, w.Part1, w.C0 = handle, p, offset
                w.Parent = p
                p.CFrame = handle.CFrame * offset
                p.Parent = model
                if group then group[#group + 1] = {w, offset} end
                return p
            end
            -- phần thân ba lô phóng theo cỡ quanh mặt lưng (z = 0.5), dây đeo giữ theo người
            local function scaled(cf) return cf.Rotation + Vector3.new(cf.X * k, cf.Y * k, 0.5 + (cf.Z - 0.5) * k) end
            local function block(role, x, y, z, sx, sy, sz, rot, material)
                return add(raw(role, Vector3.new(sx, sy, sz) * k, col(role), material or fabric),
                    scaled(CFrame.new(x, y, z) * (rot or CFrame.new())))
            end
            local function rod(role, cf, length, dia, material)
                return add(raw(role, Vector3.new(length, dia, dia) * k, col(role), material or fabric, Enum.PartType.Cylinder), scaled(cf))
            end
            local function ball(role, x, y, z, dia, material)
                return add(raw(role, Vector3.new(dia, dia, dia) * k, col(role), material or fabric, Enum.PartType.Ball),
                    scaled(CFrame.new(x, y, z)))
            end
            -- khối bo tròn: 3 khối lõi + 12 cạnh trụ + 8 góc cầu
            local function soft(role, x, y, z, sx, sy, sz, r)
                local ix, iy, iz = sx - 2 * r, sy - 2 * r, sz - 2 * r
                block(role, x, y, z, sx, iy, iz)
                block(role, x, y, z, ix, sy, iz)
                block(role, x, y, z, ix, iy, sz)
                local hx, hy, hz = ix / 2, iy / 2, iz / 2
                for _, a in ipairs({-1, 1}) do
                    for _, b in ipairs({-1, 1}) do
                        rod(role, CFrame.new(x, y + a * hy, z + b * hz), ix, 2 * r)
                        rod(role, CFrame.new(x + a * hx, y, z + b * hz) * CFrame.Angles(0, 0, math.pi / 2), iy, 2 * r)
                        rod(role, CFrame.new(x + a * hx, y + b * hy, z) * CFrame.Angles(0, math.pi / 2, 0), iz, 2 * r)
                        for _, c in ipairs({-1, 1}) do ball(role, x + a * hx, y + b * hy, z + c * hz, 2 * r) end
                    end
                end
            end
            local metal = Enum.Material.Metal
            local function buckle(x, y, z) -- khung khoá rỗng + chốt giữa
                for _, d in ipairs({-1, 1}) do
                    block("buckle", x, y + d * 0.07, z, 0.2, 0.035, 0.045, nil, metal)
                    block("buckle", x + d * 0.085, y, z, 0.035, 0.175, 0.045, nil, metal)
                end
                block("buckle", x, y, z + 0.012, 0.03, 0.17, 0.035, nil, metal)
            end
            local function zipper(x, y, z, width)
                block("trim", x, y, z, width, 0.035, 0.025)
                for i = 0, math.floor(width / 0.06) do
                    block("buckle", x - width / 2 + i * 0.06, y, z + 0.012, 0.022, 0.028, 0.012, nil, metal)
                end
                block("buckle", x + width / 2 - 0.05, y - 0.07, z + 0.03, 0.05, 0.11, 0.022, nil, metal)
            end
            local function stitches(x, y, z, width)
                for i = 0, math.floor(width / 0.11) do
                    block("trim", x - width / 2 + i * 0.11, y, z, 0.06, 0.014, 0.012)
                end
            end

            local id = s[1]
            local round = id == "leather" and 0.3 or id == "white" and 0.24 or 0.18
            -- thân: mặt trong áp lưng ở z = 0.5, mặt ngoài z = 1.22
            soft("body", 0, -0.08, 0.86, 1.5, 1.7, 0.72, round)
            block("trim", 0, -0.08, 0.52, 1.1, 1.35, 0.06) -- đệm lưng
            block("trim", 0, -0.88, 0.86, 1.2, 0.12, 0.6) -- đáy gia cố
            -- quai xách trên đỉnh
            for _, x in ipairs({-0.2, 0.2}) do rod("strap", CFrame.new(x, 0.84, 0.7) * CFrame.Angles(0, 0, math.pi / 2), 0.2, 0.085) end
            rod("strap", CFrame.new(0, 0.95, 0.7), 0.46, 0.1)
            for _, x in ipairs({-0.2, 0.2}) do ball("buckle", x, 0.77, 0.7, 0.12, metal) end

            -- túi hông + dây rút
            for _, d in ipairs({-1, 1}) do
                soft("pocket", d * 0.82, -0.42, 0.88, 0.28, 0.8, 0.52, 0.1)
                block("flap", d * 0.84, -0.01, 0.88, 0.32, 0.1, 0.56)
                block("trim", d * 0.965, -0.2, 0.88, 0.02, 0.32, 0.07)
                block("buckle", d * 0.98, -0.24, 0.88, 0.02, 0.07, 0.1, nil, metal)
                block("strap", d * 0.77, 0.26, 0.9, 0.05, 0.09, 0.6)
            end
            if id == "leather" then -- bình nước cắm túi trái
                rod("buckle", CFrame.new(-0.86, 0.14, 0.9) * CFrame.Angles(0, 0, math.pi / 2), 0.48, 0.22, metal)
                rod("trim", CFrame.new(-0.86, 0.43, 0.9) * CFrame.Angles(0, 0, math.pi / 2), 0.1, 0.13)
            end

            -- túi trước
            if id == "classic" then
                for _, d in ipairs({-1, 1}) do
                    soft("pocket", d * 0.34, -0.52, 1.28, 0.58, 0.54, 0.24, 0.07)
                    block("flap", d * 0.34, -0.3, 1.415, 0.62, 0.2, 0.04)
                    block("strap", d * 0.34, -0.43, 1.435, 0.09, 0.34, 0.025)
                    buckle(d * 0.34, -0.47, 1.46)
                    stitches(d * 0.34, -0.7, 1.405, 0.42)
                end
            else
                soft("pocket", 0, -0.45, 1.28, 1.12, 0.68, 0.26, id == "leather" and 0.12 or 0.08)
                zipper(0, -0.19, 1.412, 0.82)
                stitches(0, -0.7, 1.414, 0.88)
            end

            if id == "tactical" then -- dây MOLLE, đai nén, cuộn đồ trên đỉnh, đai hông
                for _, y in ipairs({-0.34, -0.5, -0.66}) do
                    block("strap", 0, y, 1.425, 1.0, 0.075, 0.025)
                    for x = -0.4, 0.41, 0.2 do block("trim", x, y, 1.443, 0.025, 0.085, 0.012) end
                end
                for _, d in ipairs({-1, 1}) do
                    for _, y in ipairs({0.2, -0.2, -0.62}) do
                        block("strap", d * 0.72, y, 1.0, 0.09, 0.08, 0.52)
                        block("buckle", d * 0.765, y, 1.14, 0.05, 0.12, 0.14, nil, metal)
                    end
                    block("strap", d * 0.72, -0.8, 0.52, 0.36, 0.2, 0.14)
                end
                rod("flap", CFrame.new(0, 0.82, 1.02), 1.16, 0.3)
                for _, x in ipairs({-0.36, 0.36}) do rod("strap", CFrame.new(x, 0.82, 1.02), 0.09, 0.33) end
            end

            -- nắp trên: gom lại để mở / đóng được
            group = lid
            soft("flap", 0, 0.45, 1.0, 1.36, 0.62, 0.56, id == "leather" and 0.24 or 0.15)
            block("trim", 0, 0.16, 1.285, 1.14, 0.045, 0.025)
            stitches(0, 0.22, 1.29, 1.04)
            if id == "leather" then
                zipper(0, 0.5, 1.292, 0.96)
            else
                local long = (id == "white" or id == "tactical") and 0.95 or 0.66
                for _, x in ipairs({-0.3, 0.3}) do
                    block("strap", x, 0.62 - long / 2, id == "classic" and 1.31 or 1.44, 0.11, long, 0.035)
                    block("strap", x, 0.73, 1.08, 0.11, 0.04, 0.4)
                    buckle(x, 0.66 - long * 0.62, id == "classic" and 1.345 or 1.475)
                    block("trim", x, 0.62 - long, id == "classic" and 1.31 or 1.44, 0.13, 0.07, 0.05)
                end
            end
            block("buckle", 0, 0.5, 1.292, 0.2, 0.09, 0.02, nil, metal) -- thẻ tên
            group = nil

            if straps ~= false then
                -- quai đeo: đi theo người (không phóng theo cỡ ba lô)
                local sk = style and 1 or num("BagStrap", 100, 10, 200) / 100 -- độ to của dây đeo
                local out = 0.04 * (sk - 1) -- dây dày lên thì khoá / viền nhích ra theo
                local function seg(a, b, width, thick, role)
                    width, thick = width * sk, thick * sk
                    local len = (b - a).Magnitude
                    local up = math.abs((b - a).Unit.Y) > 0.98 and Vector3.zAxis or Vector3.yAxis
                    local want = Vector3.new(width, thick, len + thick)
                    local p = raw(role, want, col(role), fabric)
                    local got = p.Size -- Roblox giới hạn cỡ nhỏ nhất của khối: mỏng hơn thì thu bằng Mesh
                    if got.X > want.X + 0.001 or got.Y > want.Y + 0.001 then
                        local m = Instance.new("BlockMesh")
                        m.Scale = want / got
                        m.Parent = p
                    end
                    add(p, CFrame.lookAt((a + b) / 2, b, up))
                end
                for _, d in ipairs({-1, 1}) do
                    local path = {Vector3.new(d * 0.45, 0.62, 0.6), Vector3.new(d * 0.6, 1.04, 0.5), Vector3.new(d * 0.66, 1.07, 0),
                        Vector3.new(d * 0.66, 1.04, -0.5), Vector3.new(d * 0.66, 0.7, -0.57), Vector3.new(d * 0.7, -0.25, -0.57),
                        Vector3.new(d * 0.86, -0.62, -0.54), Vector3.new(d * 1.03, -0.7, 0), Vector3.new(d * 0.6, -0.78, 0.56)}
                    for i = 1, #path - 1 do seg(path[i], path[i + 1], i < 6 and 0.24 or 0.11, i < 6 and 0.08 or 0.05, "strap") end
                    add(raw("buckle", Vector3.new(0.26 * sk, 0.1 * sk, 0.06), col("buckle"), metal), CFrame.new(d * 0.69, -0.14, -0.63 - out))
                    add(raw("trim", Vector3.new(0.05 * sk, 1.1, 0.02), col("trim"), fabric), CFrame.new(d * 0.68, 0.2, -0.615 - out))
                end
                seg(Vector3.new(-0.62, 0.42, -0.62), Vector3.new(0.62, 0.42, -0.62), 0.09, 0.04, "strap") -- đai ngực
                add(raw("buckle", Vector3.new(0.2 * sk, 0.15 * sk, 0.07), col("buckle"), metal), CFrame.new(0, 0.42, -0.645 - out))
            end
            return handle, lid
        end

        local model, weld, lidParts, builtSig, torso, base
        local function bagTorso()
            local char = plr.Character
            if not char then return end
            local t = char:FindFirstChild("UpperTorso")
            if t then
                return t, CFrame.new(0, -(2 - t.Size.Y) / 2, 0) * CFrame.new(0, 0, (t.Size.Z - 1) / 2)
            end
            t = char:FindFirstChild("Torso")
            if t then return t, CFrame.new() end
        end
        local function remove()
            if model then model:Destroy() end
            model, weld, lidParts, builtSig = nil, nil, nil, nil
        end
        local function sync()
            local t, c = bagTorso()
            if B.dead or Config.BagOn ~= true or getgenv().YDI_Blocked or not t then remove() return end
            local at = c * CFrame.new(0, num("BagY", 0, -1, 1), num("BagZ", 0, -0.5, 1))
            local sig = B.style()[1] .. num("BagSize", 100, 60, 220) .. "/" .. num("BagStrap", 100, 10, 200) .. tostring(at.Position)
            for _, p in ipairs(B.PARTS) do sig = sig .. B.colorOf(p[1]):ToHex() end
            if model and model.Parent == t.Parent and torso == t and builtSig == sig then return end
            if B.busy then return end
            remove()
            model = Instance.new("Model")
            model.Name = "YDI_Backpack"
            local handle
            handle, lidParts = B.build(model)
            handle.CFrame = t.CFrame * at
            weld = Instance.new("Weld")
            weld.Part0, weld.Part1, weld.C0 = t, handle, at
            weld.Parent = handle
            model.Parent = t.Parent
            torso, base, builtSig = t, at, sig
        end
        function B.worn() return model ~= nil and model.Parent ~= nil end
        function B.sig() return builtSig or "" end
        -- chỗ máng đồ bên ngoài ba lô
        function B.hang(id)
            if not B.worn() then return end
            local k = num("BagSize", 100, 60, 220) / 100
            local handle = model:FindFirstChild("Handle")
            if not handle then return end
            local function at(x, y, z) return CFrame.new(x * k, y * k, 0.5 + (z - 0.5) * k) end
            if id == "nv" then return handle, at(0, 0.3, 1.52) end
            return handle, at(1.08, -0.2, 1.05)
        end

        -- ===== Động tác: tay trái đưa ba lô ra trước và mở nắp (giữ mở khi đang chọn đồ),
        -- tay phải thò vào lấy / cất đồ, rồi đeo lại =====
        local conn, joints, after, pick
        local HOLD, RESUME, FINISH = 1.2, 2.2, 3.3 -- mở xong | bắt đầu đóng | kết thúc
        local function findJoint(char, a, b)
            for _, d in ipairs(char:GetDescendants()) do
                if (d.Name == a or d.Name == b) and (d:IsA("Motor6D") or d.ClassName == "AnimationConstraint") then return d end
            end
        end
        local function ease(a, b, t)
            local k = math.clamp((t - a) / (b - a), 0, 1)
            return k * k * k * (k * (k * 6 - 15) + 10)
        end
        local function stopAnim()
            if conn then conn:Disconnect() conn = nil end
            RunService:UnbindFromRenderStep("YDIBagShow")
            for _, j in ipairs(joints or {}) do
                if j.Parent then j.Transform = CFrame.new() end
            end
            if weld then weld.C0 = base end
            for _, e in ipairs(lidParts or {}) do e[1].C0 = e[2] end
            joints, after, pick, B.busy, B.closing = nil, nil, nil, false, false
        end
        function B.after(fn) after = fn end

        -- đường cong liền qua các mốc {thời điểm, giá trị}: không khựng ở mốc giữa, không vọt quá mốc
        local function slope(h0, d0, h1, d1)
            if d0 * d1 <= 0 then return 0 end
            local w0, w1 = 2 * h1 + h0, h1 + 2 * h0
            return (w0 + w1) / (w0 / d0 + w1 / d1)
        end
        local function hermite(p0, p1, m0, m1, h, u)
            local u2, u3 = u * u, u * u * u
            return p0 * (2 * u3 - 3 * u2 + 1) + m0 * h * (u3 - 2 * u2 + u)
                + p1 * (3 * u2 - 2 * u3) + m1 * h * (u3 - u2)
        end
        local function track(keys, t)
            local n = #keys
            if t <= keys[1][1] then return keys[1][2] end
            if t >= keys[n][1] then return keys[n][2] end
            local i = 1
            while t > keys[i + 1][1] do i = i + 1 end
            local a, b = keys[i], keys[i + 1]
            local h = b[1] - a[1]
            local u = (t - a[1]) / h
            local function axis(get)
                local p0, p1 = get(a[2]), get(b[2])
                local d = (p1 - p0) / h
                local m0, m1 = 0, 0
                if i > 1 then
                    local z = keys[i - 1]
                    m0 = slope(a[1] - z[1], (p0 - get(z[2])) / (a[1] - z[1]), h, d)
                end
                if i + 1 < n then
                    local c = keys[i + 2]
                    m1 = slope(h, d, c[1] - b[1], (get(c[2]) - p1) / (c[1] - b[1]))
                end
                return hermite(p0, p1, m0, m1, h, u)
            end
            if type(a[2]) == "number" then return axis(function(v) return v end) end
            return Vector3.new(axis(function(v) return v.X end), axis(function(v) return v.Y end), axis(function(v) return v.Z end))
        end
        -- đổi các mốc CFrame thành 2 đường: vị trí và vector xoay (chọn chiều xoay gần mốc trước nhất)
        local function splitKeys(keys)
            local pos, rot, last = {}, {}, Vector3.zero
            for i, key in ipairs(keys) do
                local ax, angle = key[2]:ToAxisAngle()
                local v = ax * angle
                if angle > 1e-4 then
                    local other = ax * (angle - 2 * math.pi)
                    if (other - last).Magnitude < (v - last).Magnitude then v = other end
                end
                last = v
                pos[i], rot[i] = {key[1], key[2].Position}, {key[1], v}
            end
            return pos, rot
        end
        local function joinCF(pos, rot, t)
            local v = track(rot, t)
            local m = v.Magnitude
            local r = m > 1e-4 and CFrame.fromAxisAngle(v / m, m) or CFrame.new()
            return r + track(pos, t)
        end
        local V = Vector3.new -- góc khớp: x = đưa ra trước, y = xoay, z = khép / dang

        -- action = nil: chỉ mở ba lô rồi giữ đến khi chọn đồ hoặc đóng bảng
        local function run(action)
            if B.busy then
                if not B.closing and action and not pick then pick = action end
                return
            end
            if not B.worn() then return end
            local char = plr.Character
            local arms = {
                rs = findJoint(char, "RightShoulder", "Right Shoulder"), ls = findJoint(char, "LeftShoulder", "Left Shoulder"),
                re = findJoint(char, "RightElbow", "RightElbow"), le = findJoint(char, "LeftElbow", "LeftElbow"),
                neck = findJoint(char, "Neck", "Neck"),
            }
            if not (arms.rs and arms.ls) then
                if action then action() end
                return
            end
            B.busy, B.closing, pick = true, false, action
            joints = {}
            for _, j in pairs(arms) do joints[#joints + 1] = j end
            local r = base.Rotation + base.Position
            -- vị trí ba lô so với lúc đang đeo
            local lifted = r * CFrame.new(-0.35, 0.22, 0.25) * CFrame.Angles(0, math.rad(-15), math.rad(10))
            local side = CFrame.new(-2.05, -0.2, 0.1) * CFrame.Angles(0, math.rad(-90), math.rad(8)) * CFrame.new(0, 0, -0.86) * r
            local front = CFrame.new(-0.3, -0.45, -1.45) * CFrame.Angles(math.rad(12), math.rad(180), 0) * CFrame.new(0, 0, -0.86) * r
            local bagPos, bagRot = splitKeys({{0.15, r}, {0.45, lifted}, {0.72, side}, {1.08, front},
                {2.25, front}, {2.55, side}, {2.82, lifted}, {3.12, r}})
            local leftKeys = {{0, V(0, 0, 0)}, {0.25, V(150, 0, -28)}, {0.45, V(95, 0, -30)}, {0.72, V(20, 0, -62)}, {1.08, V(62, 0, 24)},
                {2.25, V(62, 0, 24)}, {2.55, V(20, 0, -62)}, {2.82, V(95, 0, -30)}, {3.05, V(150, 0, -28)}, {3.3, V(0, 0, 0)}}
            local leftElbow = {{0, 0}, {0.3, 70}, {0.45, 70}, {0.9, 35}, {2.4, 35}, {2.82, 70}, {3.05, 70}, {3.3, 0}}
            local rightKeys = {{1.2, V(60, 0, -10)}, {1.42, V(102, 0, -14)}, {1.62, V(62, 0, -36)}, {1.73, V(52, 0, -40)},
                {1.84, V(62, 0, -36)}, {2.02, V(105, 0, -20)}, {2.2, V(70, 0, 0)}}
            local rightElbow = {{1.2, 30}, {1.45, 38}, {1.68, 58}, {1.78, 58}, {2.02, 35}, {2.2, 30}}
            local lidKeys = {{0.9, 0}, {1.1, 1.08}, {1.2, 1}, {2.2, 1}, {2.45, 0}}
            local headKeys = {{0.3, 0}, {1.05, -22}, {2.25, -22}, {2.8, 0}}
            local t, last, acted = 0, os.clock(), false
            local function set(j, v, amount)
                if not j or amount <= 0 then return end
                local c = j:IsA("Motor6D") and j.C0 or j.Attachment0.CFrame
                local q = c - c.Position
                local goal = q:Inverse() * CFrame.Angles(math.rad(v.X), math.rad(v.Y), math.rad(v.Z)) * q
                j.Transform = j.Transform:Lerp(goal, amount)
            end
            conn = RunService.Stepped:Connect(function()
                local now = os.clock()
                local dt = math.min(now - last, 1 / 15) -- máy lag cũng không nhảy cóc
                last = now
                if plr.Character ~= char or not (model and model.Parent) then stopAnim() return end
                local before = t
                t = t + dt
                if not pick and before <= HOLD and t >= HOLD then
                    if B.isOpen() then t = HOLD else t = RESUME end -- đóng bảng mà không chọn: cất ba lô luôn
                end
                if t >= RESUME then B.closing = true end
                if t >= FINISH then
                    local done = after
                    stopAnim()
                    if done then done() end
                    return
                end
                weld.C0 = joinCF(bagPos, bagRot, t)
                local open = track(lidKeys, t)
                local k = num("BagSize", 100, 60, 220) / 100
                local hinge = CFrame.new(0, 0.74 * k, 0.5 + 0.24 * k)
                for _, e in ipairs(lidParts) do -- mở nắp ra phía ngoài
                    e[1].C0 = hinge * CFrame.Angles(math.rad(-105) * open, 0, 0) * hinge:Inverse() * e[2]
                end
                local leftAmount = ease(0, 0.25, t) * (1 - ease(3.02, FINISH, t))
                set(arms.ls, track(leftKeys, t), leftAmount)
                set(arms.le, V(track(leftElbow, t), 0, 0), leftAmount)
                if pick then
                    local amount = ease(HOLD, 1.42, t) * (1 - ease(1.98, RESUME, t))
                    set(arms.rs, track(rightKeys, t), amount)
                    set(arms.re, V(track(rightElbow, t), 0, 0), amount)
                    if not acted and t >= 1.73 then -- tay đang ở trong ba lô: lấy ra / bỏ vào
                        acted = true
                        pick()
                    end
                end
                set(arms.neck, V(track(headKeys, t), 0, 0), ease(0.3, 0.7, t) * (1 - ease(2.5, 2.9, t)))
            end)
            RunService:BindToRenderStep("YDIBagShow", Enum.RenderPriority.Camera.Value + 6, function()
                for _, p in ipairs(model and model:GetChildren() or {}) do
                    if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
                end
            end)
        end
        function B.open() run(nil) end

        local function humanoid()
            return plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        end
        function B.take(tool)
            run(function()
                local hum = humanoid()
                if hum and tool.Parent == plr:FindFirstChildOfClass("Backpack") then
                    hum:UnequipTools()
                    hum:EquipTool(tool)
                end
            end)
        end
        function B.store()
            run(function()
                local hum = humanoid()
                if hum then hum:UnequipTools() end
            end)
        end
        local function hanging(tool)
            local W = getgenv().YDI_Waist
            local key = tool.Name == "Kính nhìn đêm" and "NVWaist" or tool.Name == "Đèn pin" and "FlashWaist"
            return key and W and W.side(key) == "bag"
        end

        -- ===== Nút mở ba lô + khung đồ bên trong =====
        local screen, panel, list, shownSig, pop
        local function mk(class, props, parent)
            local o = Instance.new(class)
            for key, v in pairs(props) do o[key] = v end
            o.Parent = parent
            return o
        end
        local function round(o, radius, color)
            mk("UICorner", {CornerRadius = UDim.new(0, radius)}, o)
            if color then mk("UIStroke", {Color = color, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
        end
        local GOLD, WHITE = Color3.fromRGB(255, 200, 80), Color3.new(1, 1, 1)
        -- nút ngoài: cùng khung đen viền trắng xám như các nút khác; chỉ dời được trong "Di chuyển nút"
        B.btn = makeTool("BagOpen", "MỞ\nBALO", 0.54, 0.22, {textSize = 12, onTap = function()
            if not (panel and B.worn()) then return end
            if not panel.Visible and B.closing then return end -- đợi cất ba lô xong
            panel.Visible = not panel.Visible
            shownSig = nil
            if panel.Visible then
                pop.Scale = 0.82
                game:GetService("TweenService"):Create(pop,
                    TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
                B.open()
            end
            B.paint()
        end})
        local function buildGui()
            screen = mk("ScreenGui", {Name = "YDI_BagGui", ResetOnSpawn = false, DisplayOrder = 8,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, (gethui and gethui()) or game:GetService("CoreGui"))
            panel = mk("Frame", {Visible = false, Active = true, AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.fromScale(0.98, 0.48), Size = UDim2.new(0.38, 0, 0.66, 0),
                BackgroundColor3 = Color3.fromRGB(24, 20, 18), BackgroundTransparency = 0.06}, screen)
            round(panel, 18, GOLD)
            mk("UISizeConstraint", {MinSize = Vector2.new(210, 190)}, panel)
            pop = mk("UIScale", {}, panel)
            mk("TextLabel", {BackgroundTransparency = 1, Text = "BALO", Font = Enum.Font.GothamBold, TextSize = 17,
                TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 8),
                Size = UDim2.new(1, -70, 0, 28)}, panel)
            local close = mk("TextButton", {Text = "X", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = WHITE,
                BackgroundColor3 = Color3.fromRGB(190, 60, 60), Position = UDim2.new(1, -40, 0, 8), Size = UDim2.fromOffset(30, 30)}, panel)
            round(close, 9)
            close.Activated:Connect(function() panel.Visible = false end)
            list = mk("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
                Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 1, -56), CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y}, panel)
            mk("UIGridLayout", {CellSize = UDim2.fromOffset(82, 82), CellPadding = UDim2.fromOffset(8, 8),
                SortOrder = Enum.SortOrder.LayoutOrder}, list)
            mk("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4)}, list)

        end
        function B.isOpen() return panel ~= nil and panel.Visible end
        function B.paint()
            if not (panel and panel.Visible) then return end
            local items, keys = {}, {}
            local backpack = plr:FindFirstChildOfClass("Backpack")
            for _, box in ipairs({plr.Character, backpack}) do
                for _, t in ipairs(box:GetChildren()) do
                    if t:IsA("Tool") then
                        local held, out = box ~= backpack, hanging(t)
                        items[#items + 1] = {t, held, out}
                        keys[#keys + 1] = tostring(t) .. tostring(held) .. tostring(out) .. t.TextureId
                    end
                end
            end
            local sig = table.concat(keys, "|")
            if sig == shownSig then return end
            shownSig = sig
            for _, c in ipairs(list:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            for i, e in ipairs(items) do
                local t, held, out = e[1], e[2], e[3]
                local cell = mk("TextButton", {Text = "", LayoutOrder = i, BackgroundColor3 = Color3.fromRGB(62, 50, 40)}, list)
                round(cell, 10, held and GOLD or out and Color3.fromRGB(110, 200, 255) or Color3.fromRGB(120, 105, 90))
                mk("ImageLabel", {BackgroundTransparency = 1, Image = t.TextureId, ScaleType = Enum.ScaleType.Fit,
                    Position = UDim2.fromScale(0.15, 0.05), Size = UDim2.fromScale(0.7, 0.54)}, cell)
                mk("TextLabel", {BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = WHITE, TextScaled = true,
                    Text = t.Name .. (held and "\n(cất vào)" or out and "\n(máng ngoài)" or ""),
                    Position = UDim2.fromScale(0.05, 0.6), Size = UDim2.fromScale(0.9, 0.38)}, cell)
                cell.Activated:Connect(function()
                    if B.closing then return end
                    panel.Visible = false
                    local hum = humanoid()
                    if not hum then return end
                    if out then -- máng ngoài: rút thẳng, không cần tháo ba lô
                        hum:UnequipTools()
                        if not held then hum:EquipTool(t) end
                    elseif held then
                        B.store()
                    else
                        B.take(t)
                    end
                end)
            end
        end

        function B.destroy()
            B.dead = true
            stopAnim()
            remove()
            if B.btn then B.btn:Destroy() end
            if screen then screen:Destroy() end
        end
        task.spawn(function()
            while getgenv().YDI_Bag == B and not B.dead and gui.Parent do
                local ok, err = pcall(function()
                    sync()
                    if B.worn() then
                        if not (screen and screen.Parent) then buildGui() end
                        screen.Enabled = true
                        B.paint()
                    elseif screen then
                        screen.Enabled = false
                        panel.Visible = false
                    end
                end)
                if not ok then warn("[YDI ba lô] " .. tostring(err)) end
                task.wait(0.2)
            end
            if getgenv().YDI_Bag == B then B.destroy() end
        end)
    end)()

    -- ===== Kho đồ riêng: thanh ô đồ dưới màn hình + bảng ba lô =====
    ;(function()
        if getgenv().YDI_Hotbar then pcall(getgenv().YDI_Hotbar.destroy) end
        local Players = game:GetService("Players")
        local StarterGui = game:GetService("StarterGui")
        local UIS = game:GetService("UserInputService")
        local plr = Players.LocalPlayer
        local HB = {active = false}
        getgenv().YDI_Hotbar = HB

        local BG, SLOT = Color3.fromRGB(18, 20, 28), Color3.fromRGB(32, 36, 50)
        local GOLD, LINE = Color3.fromRGB(255, 200, 80), Color3.fromRGB(90, 98, 125)
        local screen, bar, panel, grid, hint
        local slots, slotTool, slotName = {}, {}, {}
        local selected, sig, panelSig, hidDefault

        local function new(class, props, parent)
            local o = Instance.new(class)
            for k, v in pairs(props) do o[k] = v end
            o.Parent = parent
            return o
        end
        local function style(o, radius, color, thick)
            new("UICorner", {CornerRadius = UDim.new(0, radius)}, o)
            return new("UIStroke", {Color = color, Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
        end
        local function allTools()
            local list = {}
            for _, box in ipairs({plr.Character, plr:FindFirstChildOfClass("Backpack")}) do
                for _, t in ipairs(box:GetChildren()) do
                    if t:IsA("Tool") then list[#list + 1] = t end
                end
            end
            return list
        end
        local function equip(tool)
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not (hum and tool and tool.Parent) then return end
            if tool.Parent == char then
                hum:UnequipTools()
            else
                hum:UnequipTools()
                hum:EquipTool(tool)
            end
        end
        local function itemButton(parent, size)
            local b = new("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = SLOT,
                BackgroundTransparency = 0.15, Size = UDim2.fromOffset(size, size)}, parent)
            local stroke = style(b, 12, LINE, 1.5)
            new("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 170, 190))}, b)
            local icon = new("ImageLabel", {Name = "Icon", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
                Position = UDim2.fromScale(0.12, 0.08), Size = UDim2.fromScale(0.76, 0.66)}, b)
            local label = new("TextLabel", {Name = "Label", BackgroundTransparency = 1, Font = Enum.Font.GothamMedium,
                TextColor3 = Color3.new(1, 1, 1), TextScaled = true, TextWrapped = true}, b)
            new("UITextSizeConstraint", {MaxTextSize = 13}, label)
            return b, stroke, icon, label
        end
        local function show(tool, stroke, icon, label)
            local image = tool and tool.TextureId or ""
            icon.Image = image
            label.Text = tool and tool.Name or ""
            if image ~= "" then
                label.Position, label.Size = UDim2.fromScale(0.04, 0.72), UDim2.fromScale(0.92, 0.26)
            else
                label.Position, label.Size = UDim2.fromScale(0.08, 0.15), UDim2.fromScale(0.84, 0.7)
            end
            local on = tool and (tool.Parent == plr.Character or tool == selected)
            stroke.Color = on and GOLD or LINE
            stroke.Thickness = on and 3 or 1.5
        end

        -- giữ đúng món ở đúng ô (kể cả sau khi hồi sinh, nhận theo tên); ô trống tự nhận món chưa xếp
        local function assign(tools, count)
            local used, have = {}, {}
            for _, t in ipairs(tools) do have[t] = true end
            for i = 1, count do
                local t = slotTool[i]
                if t and have[t] and not used[t] then used[t] = true else slotTool[i] = nil end
            end
            for i = 1, count do
                if not slotTool[i] and slotName[i] then
                    for _, t in ipairs(tools) do
                        if not used[t] and t.Name == slotName[i] then slotTool[i], used[t] = t, true break end
                    end
                end
            end
            for i = 1, count do
                if not slotTool[i] then
                    for _, t in ipairs(tools) do
                        if not used[t] then slotTool[i], used[t] = t, true break end
                    end
                end
                if slotTool[i] then slotName[i] = slotTool[i].Name end
            end
            return used
        end

        local refresh
        local function tapSlot(i)
            if panel.Visible and selected then
                local old = slotTool[i]
                for j in ipairs(slots) do
                    if slotTool[j] == selected then
                        slotTool[j], slotName[j] = old, old and old.Name
                    end
                end
                slotTool[i], slotName[i] = selected, selected.Name
                selected = nil
            else
                equip(slotTool[i])
            end
            panelSig = nil
            refresh()
        end
        function HB.toggle()
            if not panel then return end
            panel.Visible = not panel.Visible
            selected, panelSig = nil, nil
            refresh()
        end

        local function build(count, size)
            if screen then screen:Destroy() end
            slots, panelSig = {}, nil
            screen = new("ScreenGui", {Name = "YDI_Inventory", ResetOnSpawn = false, DisplayOrder = 5,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, (gethui and gethui()) or game:GetService("CoreGui"))
            local gap = 6
            local width = count * (size + gap) - gap
            bar = new("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8),
                Size = UDim2.fromOffset(width, size), BackgroundTransparency = 1, BorderSizePixel = 0}, screen)
            for i = 1, count do
                local b, stroke, icon, label = itemButton(bar, size)
                b.Position = UDim2.fromOffset((i - 1) * (size + gap), 0)
                new("TextLabel", {BackgroundTransparency = 1, Text = tostring(i % 10), Font = Enum.Font.GothamBold,
                    TextSize = 11, TextColor3 = GOLD, Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(12, 12)}, b)
                b.Activated:Connect(function() tapSlot(i) end)
                slots[i] = {stroke, icon, label}
            end

            panel = new("Frame", {Visible = false, Active = true, AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -(size + 16)), Size = UDim2.new(0.6, 0, 0.55, 0),
                BackgroundColor3 = BG, BackgroundTransparency = 0.08}, screen)
            style(panel, 18, GOLD, 1.5)
            new("TextLabel", {BackgroundTransparency = 1, Text = "BALO", Font = Enum.Font.GothamBold, TextSize = 18,
                TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 8),
                Size = UDim2.new(1, -70, 0, 24)}, panel)
            hint = new("TextLabel", {BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextScaled = true,
                TextColor3 = Color3.fromRGB(190, 195, 215), TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2.fromOffset(16, 32), Size = UDim2.new(1, -32, 0, 14)}, panel)
            local close = new("TextButton", {Text = "X", Font = Enum.Font.GothamBold, TextSize = 16,
                TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.fromRGB(190, 60, 60),
                Position = UDim2.new(1, -40, 0, 8), Size = UDim2.fromOffset(30, 30)}, panel)
            style(close, 9, Color3.fromRGB(255, 160, 160), 1)
            close.Activated:Connect(HB.toggle)
            grid = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
                Position = UDim2.fromOffset(12, 52), Size = UDim2.new(1, -24, 1, -62), CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y}, panel)
            new("UIGridLayout", {CellSize = UDim2.fromOffset(size, size), CellPadding = UDim2.fromOffset(8, 8),
                SortOrder = Enum.SortOrder.LayoutOrder}, grid)
            new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4)}, grid)
        end

        function refresh()
            if not screen then return end
            local tools = allTools()
            local used = assign(tools, #slots)
            for i, s in ipairs(slots) do show(slotTool[i], s[1], s[2], s[3]) end
            if not panel.Visible then return end
            local rest, keys = {}, {tostring(selected)}
            for _, t in ipairs(tools) do
                if not used[t] then
                    rest[#rest + 1] = t
                    keys[#keys + 1] = tostring(t) .. t.TextureId .. tostring(t.Parent)
                end
            end
            hint.Text = selected and "Chạm một ô bên dưới để đưa vào, hoặc chạm lại món đó để cầm"
                or (#rest == 0 and "Ba lô không còn món nào ngoài các ô" or "Chạm một món để chọn")
            local key = table.concat(keys, "|")
            if key == panelSig then return end
            panelSig = key
            for _, c in ipairs(grid:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            for i, t in ipairs(rest) do
                local b, stroke, icon, label = itemButton(grid, 0)
                b.LayoutOrder = i
                show(t, stroke, icon, label)
                b.Activated:Connect(function()
                    if selected == t then
                        equip(t)
                        HB.toggle()
                    else
                        selected, panelSig = t, nil
                        refresh()
                    end
                end)
            end
        end

        local function setDefault(on)
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, on) end)
        end
        local function stop()
            HB.active = false
            if screen then screen:Destroy() end
            screen, panel, sig, selected = nil, nil, nil, nil
            if hidDefault then setDefault(true); hidDefault = false end
        end
        local keys = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
            Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero}
        local keyConn = UIS.InputBegan:Connect(function(input, typed)
            if typed or not HB.active then return end
            local i = table.find(keys, input.KeyCode)
            if i and slots[i] then tapSlot(i) end
        end)
        function HB.destroy()
            HB.dead = true
            keyConn:Disconnect()
            stop()
        end

        task.spawn(function()
            while getgenv().YDI_Hotbar == HB and not HB.dead and gui.Parent do
                local ok, err = pcall(function()
                    if Config.InvCustom == false or getgenv().YDI_Blocked or not plr:FindFirstChildOfClass("Backpack")
                        or not plr.Character then
                        if screen then stop() end
                        return
                    end
                    local count = math.clamp(math.floor(tonumber(Config.InvSlots) or 4), 1, 10)
                    local size = math.clamp(tonumber(Config.InvSize) or 56, 36, 96)
                    local view = workspace.CurrentCamera.ViewportSize
                    size = math.floor(math.min(size, (view.X - 24) / count - 6)) -- nhiều ô thì tự thu nhỏ cho vừa
                    local now = count .. ":" .. size
                    if now ~= sig or not (screen and screen.Parent) then
                        sig = now
                        build(count, size)
                    end
                    if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) then
                        hidDefault = true
                        setDefault(false)
                    end
                    HB.active = true
                    refresh()
                end)
                if not ok then warn("[YDI kho đồ] " .. tostring(err)) end
                task.wait(0.2)
            end
            if getgenv().YDI_Hotbar == HB then HB.destroy() end
        end)
    end)()
    -- ===== Nút Balo: bấm để mở/đóng balo nhanh (không giả lập phím, nên không làm mất nút nhảy/joystick) =====
    local function drawBackpack(btn)
        -- cỡ vừa đủ trong vòng nút (cùng cỡ với Zoom/Free Cam), không chạm viền vòng
        local box = iconBox(btn, 0.56)
        -- vẽ theo ảnh mẫu: dùng outlineShape/solidBar như Zoom và Free Cam nên màu, độ dày, độ trong giống hệt
        -- khung cắt: chỉ cho hiện một phần của hình (toạ độ theo khung icon) để chỗ nối không còn đường cắt ngang
        local function clipped(cx, cy, cw, ch, sx, sy, sw, sh, cornerPx)
            local c = Instance.new("Frame")
            c.BackgroundTransparency = 1
            c.BorderSizePixel = 0
            c.Active = false
            c.ClipsDescendants = true
            c.ZIndex = box.ZIndex
            c.Position = UDim2.fromScale(cx, cy)
            c.Size = UDim2.fromScale(cw, ch)
            c.Parent = box
            outlineShape(c, (sx - cx) / cw, (sy - cy) / ch, sw / cw, sh / ch, false, cornerPx)
        end
        -- thân balo: chữ nhật đứng, bốn góc bo mềm (x 0.22-0.78, y 0.13-1.0); ngắt ở đoạn túi hông (y 0.52-0.82)
        clipped(0.10, -0.08, 0.80, 0.60, 0.5, 0.565, 0.56, 0.87, 5)   -- phần trên thân (tới y 0.52)
        clipped(0.10, 0.82, 0.80, 0.22, 0.5, 0.565, 0.56, 0.87, 5)    -- phần dưới thân (từ y 0.82)
        -- hai túi hông nhỏ nhô ra hai bên: chỉ vẽ phần ngoài thân, nét thân chạy liền ra túi
        clipped(0.0, 0.48, 0.22, 0.38, 0.19, 0.67, 0.22, 0.30, 3)
        clipped(0.78, 0.48, 0.22, 0.38, 0.81, 0.67, 0.22, 0.30, 3)
        -- quai xách nhỏ nhô lên trên đỉnh thân (đáy quai chính là cạnh trên của thân)
        clipped(0.30, -0.08, 0.40, 0.21, 0.5, 0.13, 0.30, 0.26, 4)
        -- nét ngang ngắn: nắp túi trên
        solidBar(box, 0.5, 0.31, 0.32, 0)
        -- túi trước lớn bo góc ở giữa thân
        outlineShape(box, 0.5, 0.71, 0.34, 0.28, false, 3)
        refreshIcons()
        return box
    end
    -- giữ joystick + nút nhảy luôn hiện khi balo đang mở (một số game/balo ẩn chúng đi)
    local bpToken = 0
    local function restoreTouch()
        pcall(function() game:GetService("GuiService").TouchControlsEnabled = true end)
        pcall(function()
            local pg = player:FindFirstChildOfClass("PlayerGui")
            local touch = pg and pg:FindFirstChild("TouchGui")
            if touch then
                touch.Enabled = true
                local fr = touch:FindFirstChild("TouchControlFrame")
                if fr then
                    fr.Visible = true
                    local jb = fr:FindFirstChild("JumpButton")
                    if jb then jb.Visible = true end
                end
            end
        end)
    end
    local function enableControls()
        pcall(function()
            local ps = player:FindFirstChild("PlayerScripts")
            local pm = ps and ps:FindFirstChild("PlayerModule")
            if pm then require(pm):GetControls():Enable(true) end
        end)
    end
    local function openBackpack()
        local hb = getgenv().YDI_Hotbar
        if hb and hb.active then hb.toggle() return end -- đang dùng kho đồ riêng
        task.spawn(function()
            local SG = game:GetService("StarterGui")
            pcall(function()
                if not SG:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) then
                    SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
                end
            end)
            -- bật/tắt thẳng khung Inventory của balo mặc định (không dùng phím nên joystick + nút nhảy vẫn giữ nguyên)
            local done = false
            pcall(function()
                local rg = game:GetService("CoreGui"):FindFirstChild("RobloxGui")
                local bp = rg and rg:FindFirstChild("Backpack")
                local inv = bp and bp:FindFirstChild("Inventory")
                if inv then
                    inv.Visible = not inv.Visible
                    done = true
                    bpToken = bpToken + 1
                    local my = bpToken
                    enableControls()
                    restoreTouch()
                    task.spawn(function()
                        local t = 0
                        while my == bpToken and t < 600 do
                            restoreTouch()
                            t = t + 1
                            task.wait(0.1)
                            if not inv.Parent then break end
                            if not inv.Visible and t > 15 then break end
                        end
                        if my == bpToken then enableControls() end
                    end)
                end
            end)
            -- máy có bàn phím (PC) mà không tìm thấy khung thì dùng phím ` như cũ; trên điện thoại thì bỏ qua để khỏi mất nút nhảy
            if not done and not game:GetService("UserInputService").TouchEnabled then
                pcall(function()
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendKeyEvent(true, Enum.KeyCode.Backquote, false, game)
                    task.wait(0.05)
                    vim:SendKeyEvent(false, Enum.KeyCode.Backquote, false, game)
                end)
            end
        end)
    end
    local backBtn = makeTool("Backpack", "BALO", 0.90, 0.22, {
        draw = drawBackpack, onTap = openBackpack, textSize = 12,
    })

    -- ===== Ảnh riêng cho nút ngoài (dán link https trong Cài đặt) =====
    ;(function()
        local cache = {} -- [link] = đường dẫn ảnh đã nạp
        local dims = {}  -- [link] = kích thước ảnh (điểm ảnh), cần để cắt đúng phần trong vòng nút
        local function sizeOf(body, ext)
            local w, h
            if ext == "png" then
                local a, b, c, d, e, f, g, i = body:byte(17, 24)
                w = a * 16777216 + b * 65536 + c * 256 + d
                h = e * 16777216 + f * 65536 + g * 256 + i
            else -- jpg: tìm đoạn SOF
                local i = 3
                while i + 8 <= #body and body:byte(i) == 255 do
                    local m = body:byte(i + 1)
                    if m >= 192 and m <= 207 and m ~= 196 and m ~= 200 and m ~= 204 then
                        h = body:byte(i + 5) * 256 + body:byte(i + 6)
                        w = body:byte(i + 7) * 256 + body:byte(i + 8)
                        break
                    end
                    i = i + 2 + body:byte(i + 2) * 256 + body:byte(i + 3)
                end
            end
            if not (w and w > 0 and h > 0) then w, h = 1024, 1024 end
            local k = math.min(1, 1024 / math.max(w, h)) -- Roblox tự thu ảnh lớn về tối đa 1024
            return Vector2.new(w * k, h * k)
        end
        -- ảnh nút có sẵn (JPG 256x256 mã hoá base64) và ảnh mặc định của từng nút
        local BUILTIN = {
            flash = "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",
            board = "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",
            face = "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",
            zoom = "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",
            swap = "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",
            cam = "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",
        }
        local DEFAULTS = {ZoomHold = "@zoom", CamSwitch = "@swap", FreeCam = "@cam", NightVision = "125641036402070", Board = "@board", FaceCam = "@face", Flashlight = "@flash"}
        if Config.BtnImgVer ~= 2 then -- bỏ ảnh cũ đã gửi ở 4 nút này để dùng bộ ảnh mới (một lần)
            for name in pairs(DEFAULTS) do
                if type(Config.BtnImg) == "table" then Config.BtnImg[name] = nil end
                if type(Config.BtnImgAdj) == "table" then Config.BtnImgAdj[name] = nil end
            end
            Config.BtnImgVer = 2
            pcall(SaveConfig)
        end
        -- chỉnh sẵn cho ảnh nhìn đêm: zoom 340%, ngang -5, dọc 0
        local DEFAULT_ADJ = {NightVision = {z = 3.4, x = -0.05, y = 0}}
        if Config.NvImgVer ~= 1 then -- bỏ ảnh / chỉnh cũ của riêng nút nhìn đêm (một lần)
            if type(Config.BtnImg) == "table" then Config.BtnImg.NightVision = nil end
            if type(Config.BtnImgAdj) == "table" then Config.BtnImgAdj.NightVision = nil end
            Config.NvImgVer = 1
            pcall(SaveConfig)
        end
        if Config.ToolImgVer ~= 3 then -- bộ ảnh mới cho Zoom / Góc nhìn / Free Cam: bỏ ảnh và chỉnh cũ (một lần)
            for _, name in ipairs({"ZoomHold", "CamSwitch", "FreeCam", "Board", "FaceCam"}) do
                if type(Config.BtnImg) == "table" then Config.BtnImg[name] = nil end
                if type(Config.BtnImgAdj) == "table" then Config.BtnImgAdj[name] = nil end
            end
            Config.ToolImgVer = 3
            pcall(SaveConfig)
        end
        local function defaultAdj(name)
            -- chỉ áp cho ảnh có sẵn, không áp cho ảnh người dùng tự đổi
            local d = not (type(Config.BtnImg) == "table" and Config.BtnImg[name]) and DEFAULT_ADJ[name]
            return d and {z = d.z, x = d.x, y = d.y} or {z = 1, x = 0, y = 0}
        end
        local function urlFor(name)
            return (type(Config.BtnImg) == "table" and Config.BtnImg[name]) or DEFAULTS[name]
        end
        local function unbase64(text)
            local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
            local val = {}
            for i = 1, 64 do val[abc:byte(i)] = i - 1 end
            local out, acc, bits = {}, 0, 0
            for i = 1, #text do
                local n = val[text:byte(i)]
                if n then
                    acc, bits = acc * 64 + n, bits + 6
                    if bits >= 8 then
                        bits = bits - 8
                        out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                        acc = acc % (2 ^ bits)
                    end
                end
            end
            return table.concat(out)
        end

        local function load(url)
            if cache[url] then return cache[url] end
            local key = url:match("^@(%a+)$")
            if key then
                local asset = getcustomasset or getsynasset
                if not (asset and writefile and BUILTIN[key]) then return nil, "Máy không hỗ trợ tải ảnh" end
                local ok, res = pcall(function()
                    if not isfolder("7yd7") then makefolder("7yd7") end
                    if not isfolder("7yd7/Assets") then makefolder("7yd7/Assets") end
                    local path = "7yd7/Assets/btn_" .. key .. "_v5.jpg"
                    writefile(path, unbase64(BUILTIN[key]))
                    return asset(path)
                end)
                if not ok or not res then return nil, "Không lưu được ảnh" end
                cache[url], dims[url] = res, Vector2.new(256, 256)
                return res
            end
            -- ID Roblox: "123", "rbxassetid://123" (ID decal hay ID ảnh đều được)
            local id = url:match("^(%d+)$") or url:match("^rbxassetid://(%d+)$")
            if id then
                cache[url] = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
                dims[url] = Vector2.new(420, 420)
                return cache[url]
            end
            local asset = getcustomasset or getsynasset
            if not (asset and writefile) then return nil, "Máy không hỗ trợ tải ảnh" end
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if not ok or type(body) ~= "string" or #body < 16 then return nil, "Không tải được ảnh" end
            local ext = (body:sub(2, 4) == "PNG" and "png") or (body:byte(1) == 255 and body:byte(2) == 216 and "jpg")
            if not ext then return nil, "Link phải là ảnh PNG hoặc JPG" end
            local hash = 5381
            for i = 1, #url do hash = (hash * 33 + url:byte(i)) % 4294967296 end
            local done, res = pcall(function()
                if not isfolder("7yd7") then makefolder("7yd7") end
                if not isfolder("7yd7/Assets") then makefolder("7yd7/Assets") end
                local path = string.format("7yd7/Assets/btn_%08x.%s", hash, ext)
                writefile(path, body)
                return asset(path)
            end)
            if not done or not res then return nil, "Không lưu được ảnh" end
            cache[url], dims[url] = res, sizeOf(body, ext)
            return res
        end

        local function apply()
            local alpha = math.clamp(tonumber(Config.BtnImgTrans) or 0, 0, 100) / 100
            local v = 1 - math.clamp(tonumber(Config.BtnImgDim) or 0, 0, 100) / 100
            for name, b in pairs(toolBtns) do
                local url = urlFor(name)
                local img = b:FindFirstChild("YDI_UserImg")
                local res = url and cache[url]
                if res then
                    if not img then
                        -- ảnh bo tròn đúng bằng vòng trong của nút: ngoài vòng không hiện gì
                        img = Instance.new("ImageLabel")
                        img.Name, img.BackgroundTransparency, img.BorderSizePixel, img.Active = "YDI_UserImg", 1, 0, false
                        img.AnchorPoint, img.ScaleType = Vector2.new(0.5, 0.5), Enum.ScaleType.Stretch
                        img.ZIndex = b.ZIndex + 3
                        Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)
                        img.Parent = b
                    end
                    local adj = type(Config.BtnImgAdj) == "table" and Config.BtnImgAdj[name] or defaultAdj(name)
                    local z, x, y = adj.z or 1, adj.x or 0, adj.y or 0
                    local d = dims[url] or Vector2.new(420, 420)
                    local zoom = math.max(z, 1)
                    -- phóng to = lấy một ô vuông nhỏ hơn trong ảnh; dời = dịch ô đó (không ra ngoài ảnh)
                    local side = math.min(d.X, d.Y) / zoom
                    local left = math.clamp((d.X - side) / 2 - x * side, 0, d.X - side)
                    local top = math.clamp((d.Y - side) / 2 - y * side, 0, d.Y - side)
                    img.ImageRectSize = Vector2.new(side, side)
                    img.ImageRectOffset = Vector2.new(left, top)
                    -- thu nhỏ dưới 100%: ảnh nhỏ lại, dời được nhưng vẫn nằm trong vòng
                    local sc = math.min(z, 1)
                    local full = url:sub(1, 1) == "@" and 0.98 or 0.82 -- ảnh có sẵn đã có vòng viền nên phủ cả nút
                    local room = (1 - sc) / 2
                    img.Size = UDim2.fromScale(full * sc, full * sc)
                    img.Position = UDim2.fromScale(0.5 + full * math.clamp(x, -room, room), 0.5 + full * math.clamp(y, -room, room))
                    img.Image, img.ImageTransparency = res, alpha
                    img.ImageColor3 = Color3.new(v, v, v)
                    if b:GetAttribute("YDIOn") then img.ImageColor3 = Color3.new(v * 0.55, v, v * 0.65) end -- đang bật: ngả xanh
                    for _, c in ipairs(b:GetChildren()) do
                        if img.IsLoaded and c:GetAttribute("YDIArt") and c.Visible then
                            c:SetAttribute("YDIHidden", true)
                            c.Visible = false
                        elseif not img.IsLoaded and c:GetAttribute("YDIHidden") then
                            c:SetAttribute("YDIHidden", nil) -- ảnh chưa tải được: giữ hình vẽ gốc, không để nút trống
                            c.Visible = true
                        end
                    end
                    b.TextTransparency = img.IsLoaded and 1 or 0.1
                elseif img then
                    img:Destroy()
                    for _, c in ipairs(b:GetChildren()) do
                        if c:GetAttribute("YDIHidden") then
                            c:SetAttribute("YDIHidden", nil)
                            c.Visible = true
                        end
                    end
                    b.TextTransparency = 0.1
                end
            end
        end

        getgenv().YDI_BtnImg = {
            asset = function(url) return (load(url)) end,
            -- phóng to / thu nhỏ (dz) và dời ảnh (dx, dy); reset = true: về giữa, cỡ gốc
            adjust = function(name, dz, dx, dy, reset)
                if not urlFor(name) then return nil end
                if type(Config.BtnImgAdj) ~= "table" then Config.BtnImgAdj = {} end
                local a = (not reset and Config.BtnImgAdj[name]) or defaultAdj(name)
                a.z = math.clamp((a.z or 1) + dz, 0.5, 4)
                a.x = math.clamp((a.x or 0) + dx, -1.5, 1.5)
                a.y = math.clamp((a.y or 0) + dy, -1.5, 1.5)
                Config.BtnImgAdj[name] = a
                pcall(SaveConfig)
                apply()
                return a
            end,
            -- url rỗng = trả lại hình gốc; done(thành công, thông báo)
            set = function(name, url, done)
                url = (url or ""):match("^%s*(.-)%s*$")
                if url ~= "" and not (url:match("^https://") or url:match("^%d+$") or url:match("^rbxassetid://%d+$")) then
                    done(false, "Nhập ID ảnh (chỉ số) hoặc link https://")
                    return
                end
                task.spawn(function()
                    if url ~= "" then
                        local res, err = load(url)
                        if not res then done(false, err) return end
                    end
                    if type(Config.BtnImg) ~= "table" then Config.BtnImg = {} end
                    Config.BtnImg[name] = url ~= "" and url or nil
                    pcall(SaveConfig)
                    apply()
                    done(true, url ~= "" and "Đã đổi hình nút" or "Đã trả lại hình gốc")
                end)
            end,
        }

        task.spawn(function()
            local names = {}
            for name in pairs(DEFAULTS) do names[name] = true end
            if type(Config.BtnImg) == "table" then
                for name in pairs(Config.BtnImg) do names[name] = true end
            end
            for name in pairs(names) do task.spawn(load, urlFor(name)) end
            while gui.Parent do
                pcall(apply)
                task.wait(0.2)
            end
        end)
    end)()
    -- ===== Đuốc và ống nhòm (vật phẩm trong balo, chỉ mình bạn thấy) =====
    ;(function()
        if getgenv().YDI_Extra then pcall(getgenv().YDI_Extra.destroy) end
        local RunService = game:GetService("RunService")
        local TweenService = game:GetService("TweenService")
        local plr = game:GetService("Players").LocalPlayer
        local EX = {dead = false}
        getgenv().YDI_Extra = EX

        local function ease(k) k = math.clamp(k, 0, 1) return k * k * k * (k * (k * 6 - 15) + 10) end
        local function approach(v, goal, dt, speed)
            if v < goal then return math.min(goal, v + dt * speed) end
            return math.max(goal, v - dt * speed)
        end
        local function findJoint(char, a, b)
            for _, d in ipairs(char:GetDescendants()) do
                if (d.Name == a or d.Name == b) and (d:IsA("Motor6D") or d.ClassName == "AnimationConstraint") then return d end
            end
        end
        -- xoay khớp theo hướng của thân người (x > 0: đưa ra trước / lên), trộn với animation đang chạy theo w
        local function turn(j, x, y, z, w)
            if not j or w <= 0 then return end
            local c = j:IsA("Motor6D") and j.C0 or j.Attachment0.CFrame
            local r = c - c.Position
            j.Transform = j.Transform:Lerp(r:Inverse() * CFrame.Angles(math.rad(x), math.rad(y), math.rad(z)) * r, w)
        end
        local function joints(char)
            return {
                rs = findJoint(char, "RightShoulder", "Right Shoulder"), ls = findJoint(char, "LeftShoulder", "Left Shoulder"),
                re = findJoint(char, "RightElbow", "RightElbow"), le = findJoint(char, "LeftElbow", "LeftElbow"),
            }
        end
        local function part(root, name, size, color, material, shape)
            local p = Instance.new("Part")
            p.Name, p.Size, p.Color, p.Material = name, size, color, material or Enum.Material.SmoothPlastic
            if shape then p.Shape = shape end
            p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
            p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
            p.Parent = root
            return p
        end
        local function weldTo(handle, p, offset)
            local w = Instance.new("Weld")
            w.Part0, w.Part1, w.C0 = handle, p, offset
            p.CFrame = handle.CFrame * offset
            w.Parent = p
        end
        local UP = CFrame.Angles(0, 0, math.pi / 2) -- trụ dựng đứng
        local AHEAD = CFrame.Angles(0, math.pi / 2, 0) -- trụ hướng ra trước

        -- tay phải (R15: bàn tay) và chỗ nắm
        local function handOf(char)
            local arm = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
            if not arm then return end
            local att = arm:FindFirstChild("RightGripAttachment")
            local offset = att and att.Position or Vector3.new(0, arm.Name == "Right Arm" and -1 or 0, 0)
            return arm, arm.CFrame:PointToWorldSpace(offset)
        end
        -- đặt món đang cầm vào đúng vị trí trên thế giới (dùng mối nối sẵn có của game, không có thì tự tạo)
        local function place(item, arm, world)
            local handle = item.handle
            local w = item.weld
            if w and w == item.own then -- game vừa tự gắn đồ vào tay: dùng mối nối của game, bỏ cái tự tạo
                for _, c in ipairs(arm:GetChildren()) do
                    if c ~= w and c:IsA("Weld") and c.Part1 == handle then
                        w:Destroy()
                        item.own, w = nil, nil
                        break
                    end
                end
            end
            if not (w and w.Parent == arm) then
                w = nil
                for _, c in ipairs(arm:GetChildren()) do
                    if c:IsA("Weld") and c.Part1 == handle then w = c break end
                end
                if not w then
                    w = Instance.new("Weld")
                    w.Name = "YDI_Grip"
                    w.Part0, w.Part1 = arm, handle
                    w.Parent = arm
                    item.own = w
                end
                item.weld = w
            end
            w.C1 = CFrame.new()
            w.C0 = arm.CFrame:ToObjectSpace(world)
        end

        -- ===================== ĐUỐC =====================
        local torch = {key = "TorchOn", name = "Đuốc", lit = false, flame = 0, raise = 0}
        local FIRE_TEX, SMOKE_TEX, SPARK_TEX = "rbxasset://textures/particles/fire_main.dds",
            "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
        local function seq(...)
            local a, list = {...}, {}
            for i = 1, #a, 2 do list[#list + 1] = NumberSequenceKeypoint.new(a[i], a[i + 1]) end
            return NumberSequence.new(list)
        end
        local function emitter(parent, tex, c1, c2, size, trans, life, speed, light)
            local e = Instance.new("ParticleEmitter")
            e.Texture, e.Color = tex, ColorSequence.new(c1, c2)
            e.Size, e.Transparency = size, trans
            e.Lifetime, e.Speed = NumberRange.new(life * 0.7, life), NumberRange.new(speed * 0.7, speed)
            e.LightEmission, e.Rate = light, 0
            e.EmissionDirection = Enum.NormalId.Top
            e.Rotation, e.RotSpeed = NumberRange.new(-25, 25), NumberRange.new(-40, 40)
            e.Parent = parent
            return e
        end
        function torch.build(tool)
            local h = part(tool, "Handle", Vector3.new(0.25, 0.25, 0.25), Color3.new())
            h.Transparency = 1
            local function add(name, size, color, material, shape, offset)
                local p = part(tool, name, size, color, material, shape)
                weldTo(h, p, offset)
                return p
            end
            local function disc(name, y, height, dia, color, material)
                return add(name, Vector3.new(height, dia, dia), color, material or Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.new(0, y, 0) * UP)
            end
            local dark, bronze, gold = Color3.fromRGB(38, 26, 20), Color3.fromRGB(72, 48, 32), Color3.fromRGB(128, 94, 48)
            -- chuôi tròn dưới cùng
            add("Knob", Vector3.new(0.2, 0.2, 0.2), gold, Enum.Material.Metal, Enum.PartType.Ball, CFrame.new(0, -1.14, 0))
            disc("Foot", -1.02, 0.08, 0.23, gold)
            -- thân loe dần lên trên
            for i = 0, 9 do
                disc("Body", -0.92 + i * 0.155, 0.16, 0.15 + i * 0.014, i < 4 and dark or bronze, i < 4 and Enum.Material.Wood or Enum.Material.Metal)
            end
            for _, r in ipairs({{-0.62, 0.21}, {-0.54, 0.2}, {-0.3, 0.23}, {0.5, 0.34}}) do
                disc("Ring", r[1], 0.05, r[2], gold)
            end
            -- gân dọc chạm khắc
            for i = 1, 8 do
                local a = i * math.pi / 4
                add("Flute", Vector3.new(0.05, 0.7, 0.05), gold, Enum.Material.Metal, nil,
                    CFrame.Angles(0, a, 0) * CFrame.new(0, 0.12, -0.12) * CFrame.Angles(math.rad(-4), 0, 0))
            end
            -- đài lửa
            disc("Neck", 0.61, 0.1, 0.38, dark)
            disc("Collar", 0.69, 0.07, 0.46, gold)
            disc("Cup", 0.83, 0.22, 0.42, bronze)
            disc("CupTop", 0.99, 0.12, 0.5, dark)
            disc("Rim", 1.08, 0.06, 0.58, gold)
            for i = 1, 12 do -- viền răng cưa và hoa văn quanh đài
                local a = i * math.pi / 6
                add("Tooth", Vector3.new(0.07, 0.14, 0.05), gold, Enum.Material.Metal, nil,
                    CFrame.Angles(0, a, 0) * CFrame.new(0, 1.16, -0.27) * CFrame.Angles(math.rad(-10), 0, 0))
                add("Leaf", Vector3.new(0.06, 0.2, 0.05), gold, Enum.Material.Metal, nil,
                    CFrame.Angles(0, a, 0) * CFrame.new(0, 0.84, -0.21))
            end
            disc("Pitch", 1.14, 0.1, 0.42, Color3.fromRGB(22, 17, 14), Enum.Material.Fabric)
            torch.coals = {}
            for i, c in ipairs({{0, 1.22, 0, 0.2}, {0.11, 1.2, 0.05, 0.13}, {-0.1, 1.2, 0.07, 0.14}, {0.02, 1.2, -0.12, 0.13}}) do
                torch.coals[i] = add("Coal", Vector3.new(c[4], c[4], c[4]), Color3.fromRGB(45, 30, 22), Enum.Material.Slate, Enum.PartType.Ball, CFrame.new(c[1], c[2], c[3]))
            end
            local tip = add("Tip", Vector3.new(0.3, 0.1, 0.3), Color3.new(), nil, nil, CFrame.new(0, 1.24, 0))
            tip.Transparency = 1
            torch.tip = tip
            local Y, O, R = Color3.fromRGB(255, 245, 150), Color3.fromRGB(255, 160, 30), Color3.fromRGB(215, 55, 10)
            local flames = {
                {emitter(tip, FIRE_TEX, O, R, seq(0, 0.55, 0.35, 0.68, 1, 0.05), seq(0, 0.25, 0.7, 0.45, 1, 1), 0.65, 2.2, 0.85), 38},
                {emitter(tip, FIRE_TEX, Y, O, seq(0, 0.42, 0.4, 0.4, 1, 0), seq(0, 0.05, 0.6, 0.25, 1, 1), 0.45, 1.6, 1), 45},
                {emitter(tip, FIRE_TEX, Y, R, seq(0, 0.2, 0.3, 0.3, 1, 0), seq(0, 0.2, 1, 1), 0.6, 4, 1), 14},
                {emitter(tip, SMOKE_TEX, Color3.fromRGB(70, 65, 60), Color3.fromRGB(40, 40, 40), seq(0, 0.3, 1, 1.1), seq(0, 0.85, 0.5, 0.9, 1, 1), 1.4, 2.5, 0), 7},
                {emitter(tip, SPARK_TEX, Y, O, seq(0, 0.14, 1, 0), seq(0, 0, 1, 1), 0.8, 4.5, 1), 8},
            }
            for _, f in ipairs(flames) do f[1].Acceleration = Vector3.new(0, 3, 0) end
            flames[5][1].SpreadAngle = Vector2.new(35, 35)
            flames[1][1].SpreadAngle = Vector2.new(9, 9)
            local light = Instance.new("PointLight")
            light.Color, light.Brightness, light.Shadows = Color3.fromRGB(255, 165, 80), 0, true
            light.Parent = tip
            torch.flames, torch.light = flames, light
            return h
        end
        function torch.paint()
            if not torch.btn then return end
            torch.btn.Text = torch.lit and "TẮT\nLỬA" or "CHÂM\nLỬA"
            torch.btn:SetAttribute("YDIOn", torch.lit)
        end
        local function setLit(on)
            torch.lit = on
            torch.paint()
            if not torch.tip then return end
            if on then torch.flames[5][1]:Emit(30) torch.flames[1][1]:Emit(6) end
            for _, c in ipairs(torch.coals) do
                c.Material = on and Enum.Material.Neon or Enum.Material.Slate
                TweenService:Create(c, TweenInfo.new(0.6), {Color = on and Color3.fromRGB(255, 105, 20) or Color3.fromRGB(45, 30, 22)}):Play()
            end
        end

        -- ----- bật lửa cầm tay trái + tay đưa tới đầu đuốc -----
        local LID_OPEN, LID_SHUT = 0.55, 1.75 -- mở nắp, đóng nắp
        local SPARK, CATCH, DONE = 0.82, 1.42, 2.4 -- quẹt đá, đuốc bắt lửa, hạ tay xong
        local function sound(parent, speed, vol)
            local s = Instance.new("Sound")
            s.SoundId, s.PlaybackSpeed, s.Volume = "rbxasset://sounds/clickfast.wav", speed, vol
            s.PlayOnRemove = true
            s.Parent = parent
            s:Destroy()
        end
        local function makeLighter(char)
            local model = Instance.new("Model")
            model.Name = "YDI_Lighter"
            local h = part(model, "Handle", Vector3.new(0.1, 0.1, 0.1), Color3.new())
            h.Transparency = 1
            local function add(name, size, color, material, shape, offset)
                local p = part(model, name, size, color, material, shape)
                weldTo(h, p, offset)
                return p
            end
            local steel, brass = Color3.fromRGB(190, 192, 198), Color3.fromRGB(180, 140, 70)
            add("Body", Vector3.new(0.24, 0.32, 0.12), steel, Enum.Material.Metal, nil, CFrame.new(0, 0.06, 0))
            add("Band", Vector3.new(0.25, 0.05, 0.13), brass, Enum.Material.Metal, nil, CFrame.new(0, 0.19, 0))
            add("Chimney", Vector3.new(0.14, 0.11, 0.09), Color3.fromRGB(110, 112, 118), Enum.Material.Metal, nil, CFrame.new(-0.02, 0.27, 0))
            local lid = part(model, "Lid", Vector3.new(0.24, 0.15, 0.125), steel, Enum.Material.Metal)
            local lidWeld = Instance.new("Weld")
            lidWeld.Part0, lidWeld.Part1, lidWeld.C0 = h, lid, CFrame.new(0, 0.3, 0)
            lidWeld.Parent = lid
            local wheel = part(model, "Wheel", Vector3.new(0.08, 0.09, 0.09), Color3.fromRGB(60, 60, 64), Enum.Material.DiamondPlate, Enum.PartType.Cylinder)
            local wheelWeld = Instance.new("Weld")
            wheelWeld.Part0, wheelWeld.Part1, wheelWeld.C0 = h, wheel, CFrame.new(0.07, 0.3, 0) * AHEAD
            wheelWeld.Parent = wheel
            local wick = add("Wick", Vector3.new(0.05, 0.08, 0.05), Color3.fromRGB(230, 220, 200), Enum.Material.Fabric, nil, CFrame.new(-0.02, 0.33, 0))
            local flame = emitter(wick, FIRE_TEX, Color3.fromRGB(255, 240, 160), Color3.fromRGB(255, 120, 20),
                seq(0, 0.16, 0.4, 0.14, 1, 0), seq(0, 0.05, 1, 1), 0.28, 1.1, 1)
            local spark = emitter(wick, SPARK_TEX, Color3.fromRGB(255, 245, 200), Color3.fromRGB(255, 160, 40),
                seq(0, 0.09, 1, 0), seq(0, 0, 1, 1), 0.25, 4, 1)
            spark.SpreadAngle = Vector2.new(60, 60)
            local glow = Instance.new("PointLight")
            glow.Color, glow.Range, glow.Brightness = Color3.fromRGB(255, 170, 80), 9, 0
            glow.Parent = wick
            model.Parent = char
            return {model = model, handle = h, lid = lidWeld, wheel = wheelWeld, flame = flame, spark = spark, glow = glow}
        end
        local function stopStrike()
            torch.strike, torch.sparked, torch.opened, torch.shut = nil, nil, nil, nil
            local l = torch.lighter
            if l then
                if l.own then l.own:Destroy() end
                l.model:Destroy()
                torch.lighter = nil
            end
            if torch.ik then
                torch.ik:Destroy()
                torch.ikTarget:Destroy()
                torch.ikPole:Destroy()
                torch.ik, torch.ikTarget, torch.ikPole = nil, nil, nil
            end
        end
        local function makeIK(char)
            local hum = char:FindFirstChildOfClass("Humanoid")
            local upper, hand = char:FindFirstChild("LeftUpperArm"), char:FindFirstChild("LeftHand")
            if not (hum and upper and hand) then return end -- R6 không có khuỷu: dùng góc xoay vai
            pcall(function()
                local function point()
                    local p = part(workspace.CurrentCamera, "YDI_IKPoint", Vector3.new(0.1, 0.1, 0.1), Color3.new())
                    p.Anchored, p.Transparency = true, 1
                    p.CFrame = hand.CFrame
                    return p
                end
                torch.ikTarget, torch.ikPole = point(), point()
                local ik = Instance.new("IKControl")
                ik.Type = Enum.IKControlType.Position
                ik.ChainRoot, ik.EndEffector = upper, hand
                ik.Target, ik.Pole = torch.ikTarget, torch.ikPole
                ik.SmoothTime, ik.Weight = 0, 0
                ik.Parent = hum
                torch.ik = ik
            end)
        end
        -- s = mức tư thế châm lửa (0..1), mượt ở cả lúc đưa lên và hạ xuống
        local function strikeAmount()
            if not torch.strike then return 0, 0 end
            local t = os.clock() - torch.strike
            return ease(t / 0.65) * (1 - ease((t - 1.75) / 0.65)), t
        end
        function torch.douse() setLit(false) end
        function torch.press()
            if not torch.held or torch.strike or not torch.pre then return end
            if torch.lit then setLit(false) return end
            local char = plr.Character
            if not char then return end
            torch.strike = os.clock()
            torch.lighter = makeLighter(char)
            makeIK(char)
        end
        function torch.reset()
            stopStrike()
            torch.raise, torch.flame = 0, 0
            setLit(false)
        end
        function torch.pose(char, j, dt)
            torch.raise = approach(torch.raise, (torch.lit and not torch.strike) and 1 or 0, dt, 1.5)
            local k = ease(torch.raise)
            local s, t = strikeAmount()
            -- tay phải: cầm trước ngực; lúc châm thì đưa vào giữa; cháy rồi giơ cao
            turn(j.rs, 42 + 53 * k + 6 * s, 0, 6 * k - 22 * s, 1)
            turn(j.re, 45 - 25 * k + 8 * s, 0, 0, 1)
            if s > 0 and not torch.ik then
                turn(j.ls, 80, 0, 45, s)
                turn(j.le, 35, 0, 0, s)
            end
        end
        local function strikeStep(char, root, dt)
            local s, t = strikeAmount()
            local l = torch.lighter
            if not (torch.strike and l) then return end
            if t >= DONE then stopStrike() return end
            local hand = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
            if not hand then return end
            local head = torch.tip.Position
            local rcf = root.CFrame
            if torch.ik then
                -- đường đi của tay: hông -> dưới đầu đuốc -> chạm lửa vào đầu đuốc -> rút về
                local hip = rcf:PointToWorldSpace(Vector3.new(-1.3, -0.7, -0.35))
                local below = head + rcf:VectorToWorldSpace(Vector3.new(-0.4, -0.85, 0.12))
                local touch = head + rcf:VectorToWorldSpace(Vector3.new(-0.16, -0.5, 0.15))
                local goal = hip:Lerp(below, ease(t / 0.7))
                goal = goal:Lerp(touch, ease((t - 0.95) / 0.4) * (1 - ease((t - 1.55) / 0.3)))
                goal = goal:Lerp(hip, ease((t - 1.8) / 0.55))
                torch.ikTarget.CFrame = CFrame.new(goal)
                torch.ikPole.CFrame = CFrame.new(rcf:PointToWorldSpace(Vector3.new(-3.5, -1.8, 0.8)))
                torch.ik.Weight = ease(t / 0.4) * (1 - ease((t - 1.95) / 0.45))
            end
            local att = hand:FindFirstChild("LeftGripAttachment")
            local grip = hand.CFrame:PointToWorldSpace(att and att.Position or Vector3.new(0, hand.Name == "Left Arm" and -1 or 0, 0))
            local look = rcf.LookVector
            place(l, hand, CFrame.new(grip) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0))
            -- nắp bật mở có độ nảy, đóng lại êm
            local open = ease((t - LID_OPEN) / 0.18)
            local bounce = math.sin(math.clamp((t - LID_OPEN - 0.18) / 0.2, 0, 1) * math.pi) * 9
            local angle = math.rad(128 * open - bounce) * (1 - ease((t - LID_SHUT) / 0.16))
            l.lid.C0 = CFrame.new(-0.12, 0.225, 0) * CFrame.Angles(0, 0, angle) * CFrame.new(0.12, 0.075, 0)
            l.wheel.C0 = CFrame.new(0.07, 0.3, 0) * AHEAD * CFrame.Angles(ease((t - SPARK + 0.08) / 0.14) * 7, 0, 0)
            if not torch.opened and t >= LID_OPEN then torch.opened = true sound(l.handle, 1.5, 0.5) end
            if not torch.sparked and t >= SPARK then
                torch.sparked = true
                l.spark:Emit(16)
                sound(l.handle, 0.7, 0.8)
            end
            local burning = t >= SPARK + 0.05 and t < LID_SHUT
            l.flame.Rate = burning and 45 or 0
            l.glow.Brightness = burning and 1.2 + math.noise(os.clock() * 14, 1, 0) * 0.6 or 0
            if not torch.shut and t >= LID_SHUT then
                torch.shut = true
                l.flame:Clear()
                sound(l.handle, 1.2, 0.6)
            end
            if not torch.lit and t >= CATCH and t < LID_SHUT then setLit(true) end
        end
        function torch.update(char, dt)
            local arm, grip = handOf(char)
            local root = char:FindFirstChild("HumanoidRootPart")
            if not (arm and root) then return end
            local look = root.CFrame.LookVector
            local yaw = math.atan2(-look.X, -look.Z)
            local sway = math.sin(os.clock() * 2.3) * 0.02
            local s = strikeAmount()
            place(torch, arm, CFrame.new(grip) * CFrame.Angles(0, yaw, 0)
                * CFrame.Angles(math.rad(-14 + 4 * s) + sway, 0, math.rad(52 * s)) * CFrame.new(0, 0.55, 0))
            strikeStep(char, root, dt)
            torch.flame = approach(torch.flame, torch.lit and 1 or 0, dt, torch.lit and 1.1 or 3)
            local grow = ease(torch.flame)
            local flicker = 1 + math.noise(os.clock() * 9, 0, 0) * 0.35
            for i, f in ipairs(torch.flames) do
                f[1].Rate = torch.lit and f[2] * (i <= 2 and 0.3 + 0.7 * grow or grow) or 0
            end
            torch.light.Brightness = 2.2 * (tonumber(Config.TorchBright) or 100) / 100 * grow * flicker
            torch.light.Range = (tonumber(Config.TorchRange) or 36) * (0.96 + 0.04 * flicker)
            if torch.extra then torch.extra(dt) end
            if Config.TorchAuto == true and not torch.lit and not torch.autoDone then torch.autoDone = true setLit(true) end
        end

        -- ===================== ỐNG NHÒM =====================
        local bino = {key = "BinoOn", name = "Ống nhòm", looking = false, raise = 0}
        function bino.style() return math.clamp(math.floor(tonumber(Config.BinoStyle) or 1), 1, 2) end
        function bino.build(tool)
            local h = part(tool, "Handle", Vector3.new(0.3, 0.2, 0.4), Color3.new())
            h.Transparency = 1
            local function add(name, size, color, material, shape, offset)
                local p = part(tool, name, size, color, material, shape)
                weldTo(h, p, offset)
                return p
            end
            local function tube(name, x, y, z, length, dia, color, material) -- trụ hướng ra trước
                return add(name, Vector3.new(length, dia, dia), color, material or Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.new(x, y, z) * AHEAD)
            end
            local function box(name, x, y, z, sx, sy, sz, color, material, rz)
                return add(name, Vector3.new(sx, sy, sz), color, material or Enum.Material.Metal, nil, CFrame.new(x, y, z) * CFrame.Angles(0, 0, rz or 0))
            end
            local black, grip, rim = Color3.fromRGB(28, 29, 32), Color3.fromRGB(18, 18, 20), Color3.fromRGB(8, 8, 10)
            local silver = Color3.fromRGB(150, 153, 160)
            local function lens(x, y, z, dia, color)
                tube("LensRing", x, y, z + 0.015, 0.05, dia + 0.05, rim)
                local g = tube("Lens", x, y, z - 0.015, 0.05, dia, color, Enum.Material.Glass)
                g.Reflectance = 0.25
                tube("LensCore", x, y, z - 0.03, 0.05, dia * 0.5, Color3.fromRGB(20, 26, 45), Enum.Material.Glass).Reflectance = 0.15
                add("Glint", Vector3.new(0.06, 0.06, 0.06), Color3.fromRGB(235, 245, 255), Enum.Material.Neon, Enum.PartType.Ball,
                    CFrame.new(x - dia * 0.2, y + dia * 0.2, z - 0.035))
            end
            if bino.style() == 1 then -- ống nhòm cổ điển: vật kính to, hộp lăng kính, thị kính hẹp
                for _, d in ipairs({-1, 1}) do
                    local ox, ex = d * 0.31, d * 0.2
                    tube("Barrel", ox, -0.03, -0.3, 0.42, 0.46, grip, Enum.Material.Fabric)
                    tube("Shoulder", ox, -0.03, -0.07, 0.08, 0.42, black)
                    tube("FrontRing", ox, -0.03, -0.54, 0.1, 0.5, black)
                    tube("Trim", ox, -0.03, -0.47, 0.05, 0.49, silver)
                    lens(ox, -0.03, -0.6, 0.38, Color3.fromRGB(90, 110, 190))
                    box("Prism", d * 0.27, 0.01, 0.07, 0.34, 0.3, 0.26, grip, Enum.Material.Fabric)
                    tube("PrismRound", d * 0.31, 0.01, 0.07, 0.25, 0.37, black)
                    box("PrismPlate", d * 0.27, 0.17, 0.07, 0.27, 0.05, 0.24, black)
                    tube("Neck", ex, 0.03, 0.26, 0.16, 0.22, black)
                    tube("Diopter", ex, 0.03, 0.34, 0.07, 0.27, silver)
                    tube("EyeCup", ex, 0.03, 0.43, 0.13, 0.3, rim, Enum.Material.SmoothPlastic)
                    tube("EyeLens", ex, 0.03, 0.5, 0.05, 0.17, Color3.fromRGB(60, 80, 120), Enum.Material.Glass)
                    box("Lug", d * 0.49, 0.02, 0.09, 0.05, 0.1, 0.07, silver)
                end
                box("BridgeFront", 0, 0.08, -0.12, 0.22, 0.07, 0.12, black)
                box("BridgeBack", 0, 0.1, 0.2, 0.2, 0.07, 0.1, black)
                tube("Hinge", 0, 0.08, 0.04, 0.55, 0.11, black)
                tube("HingeCap", 0, 0.08, -0.25, 0.05, 0.13, silver)
                local function cross(name, x, y, z, length, dia, color)
                    return add(name, Vector3.new(length, dia, dia), color, Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.new(x, y, z))
                end
                cross("Focus", 0, 0.19, 0.12, 0.13, 0.16, rim)
                for i = 1, 10 do -- khía núm chỉnh nét
                    add("Ridge", Vector3.new(0.14, 0.05, 0.05), silver, Enum.Material.Metal, nil,
                        CFrame.new(0, 0.19, 0.12) * CFrame.Angles(i * math.pi / 5, 0, 0) * CFrame.new(0, 0.078, 0))
                end
            else -- ống nhòm điện tử: thân hộp, nút bấm trên nóc
                box("Body", 0, 0, 0.08, 0.72, 0.34, 0.6, black, Enum.Material.SmoothPlastic)
                box("Top", 0, 0.19, 0.11, 0.56, 0.08, 0.5, grip, Enum.Material.SmoothPlastic)
                for _, d in ipairs({-1, 1}) do
                    tube("Side", d * 0.34, 0, 0.08, 0.6, 0.36, grip, Enum.Material.Fabric)
                    tube("Hood", d * 0.25, 0, -0.37, 0.34, 0.47, black, Enum.Material.SmoothPlastic)
                    tube("HoodRing", d * 0.25, 0, -0.52, 0.1, 0.5, grip, Enum.Material.SmoothPlastic)
                    lens(d * 0.25, 0, -0.58, 0.37, Color3.fromRGB(150, 190, 215))
                    tube("EyeCup", d * 0.19, 0.03, 0.45, 0.16, 0.27, rim, Enum.Material.SmoothPlastic)
                    tube("EyeLens", d * 0.19, 0.03, 0.53, 0.05, 0.16, Color3.fromRGB(60, 80, 120), Enum.Material.Glass)
                    for i = 0, 3 do box("Rib", d * 0.52, 0, -0.05 + i * 0.1, 0.05, 0.2, 0.05, rim, Enum.Material.SmoothPlastic) end
                    add("Knob", Vector3.new(0.12, 0.13, 0.13), rim, Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.new(d * 0.21, 0.27, -0.06) * UP)
                    box("Lug", d * 0.4, 0.14, 0.34, 0.06, 0.1, 0.07, silver)
                end
                for i = 0, 3 do
                    box("Button", -0.15 + i * 0.1, 0.245, 0.14, 0.07, 0.05, 0.07, rim, Enum.Material.SmoothPlastic)
                    box("Mark", -0.15 + i * 0.1, 0.25, 0.22, 0.05, 0.05, 0.05, silver)
                end
                box("Badge", 0, 0.24, 0.31, 0.16, 0.05, 0.07, silver)
                add("Led", Vector3.new(0.05, 0.05, 0.05), Color3.fromRGB(255, 50, 40), Enum.Material.Neon, Enum.PartType.Ball, CFrame.new(0.22, 0.245, 0.31))
            end
            bino.built = bino.style()
            return h
        end

        -- màn hình nhìn qua ống: nền đen quanh vòng tròn + vạch ngắm + độ phóng
        local screen, ring, zoomText
        local function buildScreen()
            screen = Instance.new("ScreenGui")
            screen.Name, screen.ResetOnSpawn, screen.IgnoreGuiInset, screen.DisplayOrder, screen.Enabled = "7yd7item_Bino", false, true, -4, false
            screen.Parent = (gethui and gethui()) or game:GetService("CoreGui")
            ring = Instance.new("Frame")
            ring.AnchorPoint, ring.Position, ring.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1
            ring.Parent = screen
            Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
            local edge = Instance.new("UIStroke")
            edge.Color, edge.Thickness = Color3.new(), 3000
            edge.Parent = ring
            for _, v in ipairs({UDim2.new(0.3, 0, 0, 1), UDim2.new(0, 1, 0.3, 0)}) do
                local line = Instance.new("Frame")
                line.AnchorPoint, line.Position, line.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), v
                line.BackgroundColor3, line.BackgroundTransparency, line.BorderSizePixel = Color3.new(), 0.35, 0
                line.Parent = ring
            end
            zoomText = Instance.new("TextLabel")
            zoomText.BackgroundTransparency, zoomText.Font, zoomText.TextSize = 1, Enum.Font.Code, 18
            zoomText.TextColor3, zoomText.TextStrokeTransparency = Color3.fromRGB(210, 255, 210), 0.3
            zoomText.AnchorPoint, zoomText.Position, zoomText.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -18), UDim2.fromOffset(120, 24)
            zoomText.Parent = ring
        end

        local zoom, fovNow, fovBase, saved
        local function level() return zoom or math.clamp(tonumber(Config.BinoZoom) or 4, 2, 12) end
        local function firstPerson(on)
            if on and not saved then
                local cam = workspace.CurrentCamera
                saved = {min = plr.CameraMinZoomDistance, max = plr.CameraMaxZoomDistance,
                    dist = (cam.CFrame.Position - cam.Focus.Position).Magnitude}
                pcall(function()
                    plr.CameraMinZoomDistance = 0.5
                    plr.CameraMaxZoomDistance = 0.5
                end)
            elseif not on and saved then
                local s = saved
                saved = nil
                pcall(function() -- trả đúng khoảng cách camera trước khi nhìn
                    local d = math.clamp(s.dist, 0.5, s.max)
                    plr.CameraMaxZoomDistance = math.max(d, 0.5)
                    plr.CameraMinZoomDistance = d
                    task.delay(0.15, function()
                        if saved then return end
                        plr.CameraMaxZoomDistance = s.max
                        plr.CameraMinZoomDistance = s.min
                    end)
                end)
            end
        end
        local function hideBino(v)
            for _, p in ipairs(bino.tool and bino.tool:GetDescendants() or {}) do
                if p:IsA("BasePart") then p.LocalTransparencyModifier = v end
            end
        end
        local function endView()
            RunService:UnbindFromRenderStep("YDIBinoZoom")
            if screen then screen.Enabled = false end
            local cam = workspace.CurrentCamera
            if cam and fovBase then cam.FieldOfView = fovBase end
            fovNow, fovBase = nil, nil
            getgenv().YDI_BinoFov = false
            firstPerson(false)
            hideBino(0)
            if bino.stopExtra then bino.stopExtra() end
        end
        local function viewStep(dt)
            local cam = workspace.CurrentCamera
            if not cam then return end
            local inView = bino.looking and bino.raise > 0.75
            if inView then
                firstPerson(true)
                if not screen then buildScreen() end
                local vp = cam.ViewportSize
                local side = math.min(vp.X, vp.Y) * 0.92
                ring.Size = UDim2.fromOffset(side, side)
                zoomText.Text = string.format("x%.1f", level())
                screen.Enabled = true
                hideBino(1)
            else
                if screen then screen.Enabled = false end
                hideBino(0)
                if not bino.looking then firstPerson(false) end
            end
            local goal = inView and fovBase / level() or fovBase
            fovNow = fovNow + (goal - fovNow) * math.min(dt * 10, 1)
            if bino.view then bino.view(cam, inView) end
            cam.FieldOfView = fovNow
            if not bino.looking and math.abs(fovNow - fovBase) < 0.2 then endView() end
        end
        function bino.paint()
            if not bino.btn then return end
            bino.btn.Text = bino.looking and "BỎ\nXUỐNG" or "NHÌN\nXA"
            bino.btn:SetAttribute("YDIOn", bino.looking)
        end
        function bino.toggle()
            if not bino.held then return end
            bino.looking = not bino.looking
            getgenv().YDI_BinoLooking = bino.looking
            bino.paint()
            if bino.looking and not fovBase then
                fovBase = workspace.CurrentCamera.FieldOfView
                fovNow = fovBase
                getgenv().YDI_BinoFov = true
                -- chạy sau camera của script emote nên hai script không giành nhau góc nhìn
                RunService:BindToRenderStep("YDIBinoZoom", Enum.RenderPriority.Camera.Value + 6, viewStep)
            end
        end
        function bino.step(d)
            if not bino.looking then return end
            zoom = math.clamp(level() + d * math.max(1, math.floor(level() / 8)), 2, bino.maxZoom())
        end
        function bino.reset()
            bino.looking, bino.raise, zoom = false, 0, nil
            getgenv().YDI_BinoLooking = false
            bino.paint()
            endView()
        end
        function bino.pose(char, j, dt)
            bino.raise = approach(bino.raise, bino.looking and 1 or 0, dt, 2.4)
            local k = ease(bino.raise)
            local r6 = j.re == nil
            -- hạ: cầm một tay trước bụng; nâng: hai tay đưa lên mắt
            turn(j.rs, 30 + (r6 and 80 or 55) * k, 0, -(26 * k), 1)
            turn(j.re, 50 + 30 * k, 0, 0, 1)
            turn(j.ls, (r6 and 110 or 85) * k, 0, 26 * k, k)
            turn(j.le, 80 * k, 0, 0, k)
        end
        function bino.update(char)
            local arm, grip = handOf(char)
            local head, root = char:FindFirstChild("Head"), char:FindFirstChild("HumanoidRootPart")
            if not (arm and head and root) then return end
            local look = root.CFrame.LookVector
            local low = CFrame.new(grip) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
            local eyes = head.CFrame * CFrame.new(0, head.Size.Y * 0.12, -(head.Size.Z / 2 + 0.52))
            place(bino, arm, low:Lerp(eyes, ease(bino.raise)))
        end

        -- ===================== PHẦN MỞ RỘNG: DÙ NHẢY, ĐUỐC+, ỐNG NHÒM+ =====================
        local chute = {key = "ChuteOn", name = "Dù nhảy", open = false}
        ;(function()
            local UIS = game:GetService("UserInputService")
            local function cfg(k, d) local v = tonumber(Config[k]) if v == nil then return d end return v end
            local function char() return plr.Character end
            local function rootHum()
                local c = char()
                if c then return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid"), c end
            end
            local function rayDown(origin, ignore)
                local p = RaycastParams.new()
                p.FilterType, p.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ignore
                return workspace:Raycast(origin, Vector3.new(0, -5000, 0), p)
            end

            -- ---------- gió (dùng chung cho dù và đuốc) ----------
            local function wind()
                local power = cfg("ChuteWind", 8)
                if power <= 0 then return Vector3.zero end
                local t = os.clock()
                local gust = cfg("ChuteGust", 40) / 100
                local a = math.rad(cfg("ChuteWindDir", 90) + math.noise(t * 0.13, 3.1, 0) * 60 * gust)
                local k = math.max(0, 1 + math.noise(t * 0.7, 7.7, 0) * 2 * gust)
                return Vector3.new(math.sin(a), 0, -math.cos(a)) * power * k
            end

            -- ===================== DÙ NHẢY =====================
            local COLORS = {
                {Color3.fromRGB(52, 66, 34), Color3.fromRGB(66, 82, 44)},
                {Color3.fromRGB(200, 40, 35), Color3.fromRGB(240, 240, 240)},
                {Color3.fromRGB(30, 80, 200), Color3.fromRGB(90, 170, 255)},
                {Color3.fromRGB(255, 130, 20), Color3.fromRGB(255, 200, 40)},
                {Color3.fromRGB(240, 240, 240), Color3.fromRGB(200, 205, 215)},
                {Color3.fromRGB(20, 20, 24), Color3.fromRGB(45, 45, 52)},
            }
            local model, panels, lines, risers, streaks, hud, conn, diving
            local openAt, tiltX, tiltZ, yawNow = 0, 0, 0, 0

            function chute.build(tool)
                local h = part(tool, "Handle", Vector3.new(0.7, 0.8, 0.35), Color3.fromRGB(52, 66, 34), Enum.Material.Fabric)
                for _, y in ipairs({-0.2, 0.2}) do
                    weldTo(h, part(tool, "Strap", Vector3.new(0.74, 0.1, 0.39), Color3.fromRGB(25, 25, 25), Enum.Material.Fabric), CFrame.new(0, y, 0))
                end
                weldTo(h, part(tool, "Ring", Vector3.new(0.08, 0.2, 0.2), Color3.fromRGB(190, 190, 195), Enum.Material.Metal, Enum.PartType.Cylinder), CFrame.new(0.4, 0.25, 0))
                return h
            end

            local function anchored(name, color, material)
                local p = part(model, name, Vector3.new(0.1, 0.1, 0.1), color, material or Enum.Material.Fabric)
                p.Anchored = true
                return p
            end
            local function destroyModel()
                if model then model:Destroy() model = nil end
                panels, lines, risers, streaks = nil, nil, nil, nil
            end
            local built
            local function ensureModel()
                local n = math.floor(cfg("ChuteLines", 32))
                local gores = math.floor(cfg("ChuteGores", 12))
                local col = math.floor(cfg("ChuteColor", 1))
                local sig = n .. "|" .. gores .. "|" .. col
                if model and model.Parent and built == sig then return end
                destroyModel()
                built = sig
                model = Instance.new("Model")
                model.Name = "YDI_Parachute"
                model.Parent = workspace.CurrentCamera
                panels, lines, risers, streaks = {}, {}, {}, {}
                for i = 1, gores do
                    local c
                    if col >= 7 then c = Color3.fromHSV((i - 1) / gores, 0.85, 0.95)
                    else c = COLORS[math.clamp(col, 1, 6)][i % 2 + 1] end
                    panels[i] = {top = anchored("Gore", c), front = anchored("Lip", c), rib = anchored("Rib", Color3.fromRGB(20, 24, 14))}
                end
                for i = 1, n do lines[i] = anchored("Line", Color3.fromRGB(35, 35, 35), Enum.Material.SmoothPlastic) end
                for i = 1, 2 do risers[i] = anchored("Riser", Color3.fromRGB(25, 25, 25)) end
                risers[3] = anchored("Pack", Color3.fromRGB(52, 66, 34))
                for i = 1, 24 do
                    local s = anchored("Wind", Color3.new(1, 1, 1), Enum.Material.Neon)
                    s.Transparency = 1
                    streaks[i] = {p = s, seed = math.random() * 100}
                end
            end

            local function segment(p, a, b, th)
                local d = (b - a).Magnitude
                p.Size = Vector3.new(th, th, math.max(d, 0.05))
                p.CFrame = CFrame.lookAt((a + b) / 2, b)
            end

            local function draw(root, k, w, dt)
                ensureModel()
                local span = cfg("ChuteSize", 16) * (0.2 + 0.8 * k)
                local len = cfg("ChuteLineLen", 11) * (0.5 + 0.5 * k)
                local depth = span * 0.4
                local amax = math.rad(68)
                local R = span / (2 * math.sin(amax))

                -- nghiêng theo hướng bay + nghiêng tự chỉnh + lắc theo gió
                local look = root.CFrame.LookVector
                local yawGoal = math.atan2(-look.X, -look.Z)
                local diff = (yawGoal - yawNow + math.pi) % (2 * math.pi) - math.pi
                yawNow = yawNow + diff * math.min(dt * 4, 1)
                local yaw = CFrame.Angles(0, yawNow, 0)
                local v = root.AssemblyLinearVelocity
                local lv = yaw:VectorToObjectSpace(Vector3.new(v.X, 0, v.Z))
                local maxTilt = math.rad(cfg("ChuteTilt", 20))
                local sway = math.rad(cfg("ChuteSway", 6))
                local t = os.clock()
                local gx = math.clamp(lv.Z / 30, -1, 1) * maxTilt + math.noise(t * 0.8, 0, 0) * sway
                local gz = -math.clamp(lv.X / 30, -1, 1) * maxTilt + math.rad(-cfg("ChuteLean", 0)) + math.sin(t * 1.3) * sway * 0.6
                tiltX = tiltX + (gx - tiltX) * math.min(dt * 3, 1)
                tiltZ = tiltZ + (gz - tiltZ) * math.min(dt * 3, 1)

                local anchor = root.Position + Vector3.new(0, 1.2, 0)
                local base = CFrame.new(anchor) * yaw * CFrame.Angles(tiltX, 0, tiltZ)
                local canopy = base * CFrame.new(0, len, 0)
                local function at(a, z, drop)
                    local arch = 1 - (z / math.max(depth * 0.5, 0.1)) ^ 2 * 0.25
                    return Vector3.new(R * math.sin(a), R * (math.cos(a) - math.cos(amax)) * 0.95 * arch - (drop or 0), z)
                end
                local n = #panels
                local th = math.max(span * 0.012, 0.12)
                for i, e in ipairs(panels) do
                    local a0 = -amax + (i - 1) / n * 2 * amax
                    local a1 = a0 + 2 * amax / n
                    local mid = (a0 + a1) / 2
                    local puff = math.sin(t * 7 + i * 1.7) * math.min(w.Magnitude, 30) * 0.003
                    local p0, p1 = at(a0, 0), at(a1, 0)
                    local chord = (p1 - p0).Magnitude
                    local rot = CFrame.Angles(0, 0, math.atan2(p1.Y - p0.Y, p1.X - p0.X))
                    local center = (p0 + p1) / 2 + Vector3.new(0, puff + th, 0)
                    e.top.Size = Vector3.new(chord * 1.04, th, depth * (1 - math.abs(mid) / amax * 0.3))
                    e.top.CFrame = canopy * CFrame.new(center) * rot
                    e.front.Size = Vector3.new(chord * 1.02, math.max(span * 0.045, 0.2), th)
                    e.front.CFrame = canopy * CFrame.new(center + Vector3.new(0, -span * 0.022, -e.top.Size.Z / 2)) * rot
                    segment(e.rib, canopy * at(a0, -depth * 0.4, -th * 2), canopy * at(a0, depth * 0.4, -th * 2), th)
                end

                local shoulder = {base * CFrame.new(-0.8, 1.6, 0), base * CFrame.new(0.8, 1.6, 0)}
                local thick = cfg("ChuteLineTh", 4) / 100
                local rows = 4
                local per = math.ceil(#lines / rows)
                for i, ln in ipairs(lines) do
                    local row = (i - 1) % rows
                    local col = math.floor((i - 1) / rows)
                    local u = per > 1 and col / (per - 1) or 0.5
                    local a = -amax + u * 2 * amax
                    local z = (row / (rows - 1) - 0.5) * depth * 0.75
                    segment(ln, shoulder[a < 0 and 1 or 2].Position, canopy * at(a, z), thick)
                end
                for i = 1, 2 do
                    segment(risers[i], (root.CFrame * CFrame.new(i == 1 and -0.6 or 0.6, 0.8, 0)).Position, shoulder[i].Position, 0.14)
                end
                risers[3].Size = Vector3.new(1.3, 1.5, 0.55)
                risers[3].CFrame = root.CFrame * CFrame.new(0, 0.2, 0.8)

                local show = Config.ChuteStreak ~= false and w.Magnitude > 1
                local dir = w.Magnitude > 0 and w.Unit or Vector3.xAxis
                local side = dir:Cross(Vector3.yAxis)
                for _, s in ipairs(streaks) do
                    local u = (t * (0.3 + w.Magnitude / 60) + s.seed) % 1
                    local pos = root.Position + dir * (u * 60 - 30) + side * ((s.seed * 7.3) % 40 - 20) + Vector3.new(0, (s.seed * 3.7) % 24 - 6, 0)
                    s.p.Size = Vector3.new(0.05, 0.05, 1 + w.Magnitude / 10)
                    s.p.CFrame = CFrame.lookAt(pos, pos + dir)
                    s.p.Transparency = show and 1 - math.sin(u * math.pi) * 0.5 or 1
                end
            end

            local function buildHud()
                hud = Instance.new("ScreenGui")
                hud.Name, hud.ResetOnSpawn, hud.IgnoreGuiInset = "7yd7item_ChuteHud", false, true
                hud.Parent = (gethui and gethui()) or game:GetService("CoreGui")
                local l = Instance.new("TextLabel")
                l.Name, l.BackgroundTransparency, l.Font, l.TextSize = "T", 1, Enum.Font.Code, 18
                l.TextColor3, l.TextStrokeTransparency = Color3.new(1, 1, 1), 0.2
                l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 60), UDim2.fromOffset(420, 24)
                l.Parent = hud
            end

            function chute.paint()
                if chute.btn then chute.btn.Text = chute.open and "CẮT\nDÙ" or "BUNG\nDÙ" end
            end
            function chute.close()
                chute.open = false
                destroyModel()
                chute.paint()
            end
            function chute.press()
                if not chute.held then return end
                if chute.open then chute.close() return end
                local root, hum, c = rootHum()
                if not root then return end
                if hum.FloorMaterial ~= Enum.Material.Air then
                    pcall(getgenv().Notify, {Title = "Dù nhảy", Content = "Hãy nhảy từ trên cao rồi mới bung dù.", Duration = 3})
                    return
                end
                chute.open, openAt = true, os.clock()
                local look = root.CFrame.LookVector
                yawNow = math.atan2(-look.X, -look.Z)
                chute.paint()
            end
            function chute.dive(on) diving = on end

            local function physics(dt)
                local root, hum, c = rootHum()
                if not (root and hum and hum.Health > 0 and chute.held) then
                    if chute.open then chute.close() end
                    return
                end
                local v = root.AssemblyLinearVelocity
                local air = hum.FloorMaterial == Enum.Material.Air
                local hit = rayDown(root.Position, {c, workspace.CurrentCamera})
                local height = hit and (root.Position.Y - hit.Position.Y - 3) or nil
                if not chute.open and Config.ChuteAuto == true and air and v.Y < -40
                    and (not height or height <= cfg("ChuteAutoH", 150)) then
                    chute.press()
                end
                if not hud then buildHud() end
                hud.T.Text = string.format("Cao: %s  |  Rơi: %d  |  Gió: %d", height and math.floor(math.max(height, 0)) or "--",
                    math.floor(math.max(-v.Y, 0)), math.floor(wind().Magnitude))
                hud.Enabled = air
                if not chute.open then
                    if diving and air then
                        root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y - 150 * dt, -cfg("ChuteDive", 120)), v.Z)
                    end
                    return
                end
                if not air and os.clock() - openAt > 0.4 then chute.close() return end
                local k = ease((os.clock() - openAt) / math.max(cfg("ChuteOpenTime", 1), 0.1))
                local fall = diving and cfg("ChuteDive", 120) or cfg("ChuteFall", 14)
                local y = v.Y
                if y < -fall then y = y + (-fall - y) * math.min(dt * 5 * k, 1)
                elseif diving then y = math.max(y - 150 * dt, -fall) end
                local w = wind()
                local goal = hum.MoveDirection * cfg("ChuteGlide", 28) + w
                local flat = Vector3.new(v.X, 0, v.Z):Lerp(goal, math.min(dt * 2 * k, 1))
                root.AssemblyLinearVelocity = Vector3.new(flat.X, y, flat.Z)
                draw(root, k, w, dt)
            end

            function chute.reset()
                diving = false
                chute.close()
                if conn then conn:Disconnect() conn = nil end
                if hud then hud:Destroy() hud = nil end
            end
            function chute.pose(c, j, dt)
                chute.raise = approach(chute.raise or 0, chute.open and 1 or 0, dt, 3)
                local k = ease(chute.raise)
                turn(j.rs, 165, 0, 18, k)
                turn(j.ls, 165, 0, -18, k)
                turn(j.re, 20, 0, 0, k)
                turn(j.le, 20, 0, 0, k)
            end
            function chute.update(c, dt)
                if not conn then conn = RunService.Heartbeat:Connect(physics) end
                local arm, grip = handOf(c)
                local root = c:FindFirstChild("HumanoidRootPart")
                if not (arm and root) then return end
                place(chute, arm, CFrame.new(grip) * root.CFrame.Rotation * CFrame.new(0, -0.4, 0))
                for _, p in ipairs(chute.tool:GetDescendants()) do
                    if p:IsA("BasePart") then p.LocalTransparencyModifier = chute.open and 1 or 0 end
                end
            end

            -- ===================== ĐUỐC: CHỨC NĂNG THÊM =====================
            local FIRE = {
                {"Lửa thường"}, {"Đỏ", Color3.fromRGB(255, 50, 30)}, {"Xanh dương", Color3.fromRGB(50, 130, 255)},
                {"Xanh lá", Color3.fromRGB(70, 255, 90)}, {"Tím", Color3.fromRGB(180, 70, 255)},
                {"Trắng", Color3.fromRGB(235, 240, 255)}, {"Cầu vồng"},
            }
            local planted = {}
            local original = setmetatable({}, {__mode = "k"})
            local function scaled(seqv, k)
                local out = {}
                for i, kp in ipairs(seqv.Keypoints) do out[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * k) end
                return NumberSequence.new(out)
            end
            local function fireColor()
                local i = math.clamp(math.floor(cfg("TorchColor", 1)), 1, 7)
                if i == 7 then return Color3.fromHSV(os.clock() * 0.15 % 1, 0.9, 1) end
                return FIRE[i][2]
            end
            function torch.extra(dt)
                if not torch.flames then return end
                local size = cfg("TorchFlame", 100) / 100
                local color = fireColor()
                local w = wind()
                for i, f in ipairs(torch.flames) do
                    local e = f[1]
                    local o = original[e]
                    if not o then o = {size = e.Size, color = e.Color} original[e] = o end
                    if o.k ~= size then o.k = size e.Size = scaled(o.size, size) end
                    if i <= 3 or i == 5 then e.Color = color and ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), i == 2 and 0.45 or 0), color) or o.color end
                    e.Acceleration = Vector3.new(0, 3, 0) + w * 0.18
                end
                if Config.TorchSmoke == false then torch.flames[4][1].Rate = 0 end
                if Config.TorchSpark == false then torch.flames[5][1].Rate = 0 else torch.flames[5][1].Rate = torch.flames[5][1].Rate * cfg("TorchSparkAmt", 100) / 100 end
                torch.light.Color = color or Color3.fromRGB(255, 165, 80)
                torch.light.Shadows = Config.TorchShadow ~= false
                torch.light.Brightness = torch.light.Brightness * (1 + math.noise(os.clock() * 13, 5, 0) * cfg("TorchFlicker", 30) / 100)
                -- thời gian cháy và tắt khi ngâm nước
                if torch.lit then
                    torch.burn = (torch.burn or 0) + dt
                    local fuel = cfg("TorchFuel", 0)
                    local _, hum = rootHum()
                    local wet = Config.TorchWater ~= false and hum and hum:GetState() == Enum.HumanoidStateType.Swimming
                    if wet or (fuel > 0 and torch.burn > fuel * 60) then torch.douse() end
                else
                    torch.burn = 0
                end
            end

            local function stake(cf, velocity)
                local root = rootHum()
                if not root then return end
                local m = Instance.new("Model")
                m.Name = "YDI_PlacedTorch"
                m.Parent = workspace.CurrentCamera
                local stick = part(m, "Stick", Vector3.new(2.4, 0.2, 0.2), Color3.fromRGB(72, 48, 32), Enum.Material.Wood, Enum.PartType.Cylinder)
                local head = part(m, "Head", Vector3.new(0.4, 0.4, 0.4), Color3.fromRGB(255, 110, 20), Enum.Material.Neon, Enum.PartType.Ball)
                stick.Anchored, head.Anchored = true, true
                local color = fireColor() or Color3.fromRGB(255, 150, 40)
                head.Color = color
                local size = cfg("TorchFlame", 100) / 100
                local e = emitter(head, FIRE_TEX, color:Lerp(Color3.new(1, 1, 1), 0.3), color,
                    seq(0, 0.6 * size, 0.4, 0.7 * size, 1, 0), seq(0, 0.1, 0.7, 0.4, 1, 1), 0.7, 2.4, 0.9)
                e.Rate = 45
                local light = Instance.new("PointLight")
                light.Color, light.Range, light.Brightness = color, cfg("TorchRange", 36), 2
                light.Parent = head
                local function set(c)
                    stick.CFrame = c * CFrame.Angles(0, 0, math.pi / 2)
                    head.CFrame = c * CFrame.new(0, 1.3, 0)
                end
                set(cf)
                planted[#planted + 1] = m
                while #planted > cfg("TorchMax", 10) do table.remove(planted, 1):Destroy() end
                if not velocity then return end
                task.spawn(function()
                    local pos, spin, t = cf.Position, 0, 0
                    local params = RaycastParams.new()
                    params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {char(), workspace.CurrentCamera}
                    while m.Parent and t < 8 do
                        local dt = RunService.Heartbeat:Wait()
                        t = t + dt
                        velocity = velocity + (Vector3.new(0, -60, 0) + wind() * 0.3) * dt
                        local hit = workspace:Raycast(pos, velocity * dt, params)
                        if hit then set(CFrame.new(hit.Position + hit.Normal * 0.6)) break end
                        pos = pos + velocity * dt
                        spin = spin + dt * 9
                        set(CFrame.new(pos) * CFrame.Angles(spin, 0, 0))
                    end
                end)
            end
            function torch.throw()
                local root = rootHum()
                if not (root and torch.held and torch.lit) then return end
                local dir = workspace.CurrentCamera.CFrame.LookVector
                stake(CFrame.new(root.Position + root.CFrame.LookVector * 2 + Vector3.new(0, 2, 0)),
                    (dir + Vector3.new(0, 0.35, 0)).Unit * cfg("TorchThrow", 60))
            end
            function torch.plant()
                local root, _, c = rootHum()
                if not (root and torch.held) then return end
                local pos = root.Position + root.CFrame.LookVector * 3
                local hit = rayDown(pos + Vector3.new(0, 2, 0), {c, workspace.CurrentCamera})
                if hit then stake(CFrame.new(hit.Position + Vector3.new(0, 1.1, 0))) end
            end
            function torch.clear()
                for _, m in ipairs(planted) do m:Destroy() end
                planted = {}
            end
            function torch.nextColor()
                Config.TorchColor = math.floor(cfg("TorchColor", 1)) % 7 + 1
                pcall(SaveConfig)
                pcall(getgenv().Notify, {Title = "Đuốc", Content = "Màu: " .. FIRE[Config.TorchColor][1], Duration = 2})
            end

            -- ===================== ỐNG NHÒM: CHỨC NĂNG THÊM =====================
            local overlay, info, reticle, effect, marks = nil, nil, {}, nil, {}
            local FILTERS = {
                {"Thường", Color3.new(1, 1, 1), 0, 0}, {"Xanh lá", Color3.fromRGB(140, 255, 150), -0.8, 0.15},
                {"Hổ phách", Color3.fromRGB(255, 205, 120), -0.3, 0.1}, {"Đen trắng", Color3.new(1, 1, 1), -1, 0.2},
                {"Xanh lạnh", Color3.fromRGB(175, 205, 255), -0.2, 0.05},
            }
            local DIRS = {"Bắc", "Đông Bắc", "Đông", "Đông Nam", "Nam", "Tây Nam", "Tây", "Tây Bắc"}
            local function aim()
                local cam = workspace.CurrentCamera
                local p = RaycastParams.new()
                p.FilterType, p.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {char(), cam}
                return workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 5000, p)
            end
            local function line(x, y, w, h)
                local f = Instance.new("Frame")
                f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y), UDim2.fromOffset(w, h)
                f.BorderSizePixel, f.Parent = 0, overlay
                reticle[#reticle + 1] = f
                return f
            end
            local drawn
            local function drawReticle(kind)
                if drawn == kind then return end
                drawn = kind
                for _, f in ipairs(reticle) do f:Destroy() end
                reticle = {}
                if kind == 2 then -- vạch đo cự ly
                    line(0.5, 0.5, 200, 1) line(0.5, 0.5, 1, 140)
                    for i = -5, 5 do
                        if i ~= 0 then line(0.5, 0.5, 1, i % 5 == 0 and 16 or 8).Position = UDim2.new(0.5, i * 18, 0.5, 0) end
                    end
                    for i = 1, 4 do line(0.5, 0.5, 30 - i * 5, 1).Position = UDim2.new(0.5, 0, 0.5, i * 16) end
                elseif kind == 3 then -- chấm giữa
                    Instance.new("UICorner", line(0.5, 0.5, 6, 6)).CornerRadius = UDim.new(1, 0)
                elseif kind == 4 then -- khung góc
                    for _, sx in ipairs({-1, 1}) do
                        for _, sy in ipairs({-1, 1}) do
                            line(0.5, 0.5, 30, 2).Position = UDim2.new(0.5, sx * 55, 0.5, sy * 40)
                            line(0.5, 0.5, 2, 24).Position = UDim2.new(0.5, sx * 70, 0.5, sy * 29)
                        end
                    end
                end
                for _, f in ipairs(reticle) do f.BackgroundColor3 = Color3.fromRGB(255, 70, 60) end
            end
            function bino.maxZoom() return math.clamp(cfg("BinoMax", 30), 12, 60) end
            function bino.mark()
                if not bino.looking then return end
                local hit = aim()
                if not hit then return end
                local p = part(workspace.CurrentCamera, "YDI_Mark", Vector3.new(0.6, 0.6, 0.6), Color3.fromRGB(255, 60, 60), Enum.Material.Neon, Enum.PartType.Ball)
                p.Anchored, p.Position = true, hit.Position
                local g = Instance.new("BillboardGui")
                g.Size, g.StudsOffset, g.AlwaysOnTop, g.Parent = UDim2.fromOffset(120, 26), Vector3.new(0, 2, 0), true, p
                local t = Instance.new("TextLabel")
                t.BackgroundTransparency, t.Size, t.Font, t.TextSize = 1, UDim2.fromScale(1, 1), Enum.Font.GothamBold, 15
                t.TextColor3, t.TextStrokeTransparency, t.Parent = Color3.fromRGB(255, 230, 120), 0.1, g
                marks[#marks + 1] = {p = p, t = t}
                while #marks > cfg("BinoMarks", 5) do table.remove(marks, 1).p:Destroy() end
            end
            function bino.clearMarks()
                for _, m in ipairs(marks) do m.p:Destroy() end
                marks = {}
            end
            function bino.nextFilter()
                Config.BinoFilter = math.floor(cfg("BinoFilter", 1)) % #FILTERS + 1
                pcall(SaveConfig)
            end
            function bino.stopExtra()
                if overlay then overlay:Destroy() overlay, drawn, reticle = nil, nil, {} end
                if effect then effect:Destroy() effect = nil end
            end
            function bino.view(cam, visible)
                if not visible then bino.stopExtra() return end
                if not overlay then
                    overlay = Instance.new("ScreenGui")
                    overlay.Name, overlay.ResetOnSpawn, overlay.IgnoreGuiInset, overlay.DisplayOrder = "7yd7item_BinoHud", false, true, -3
                    overlay.Parent = (gethui and gethui()) or game:GetService("CoreGui")
                    info = Instance.new("TextLabel")
                    info.BackgroundTransparency, info.Font, info.TextSize = 1, Enum.Font.Code, 17
                    info.TextColor3, info.TextStrokeTransparency = Color3.fromRGB(210, 255, 210), 0.2
                    info.AnchorPoint, info.Position, info.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 40), UDim2.fromOffset(360, 66)
                    info.Parent = overlay
                end
                drawReticle(math.floor(cfg("BinoReticle", 2)))
                local look = cam.CFrame.LookVector
                local deg = (math.deg(math.atan2(look.X, -look.Z)) + 360) % 360
                local hit = aim()
                local root = rootHum()
                info.Text = string.format("Cự ly: %s stud\nHướng: %s %d°  Ngẩng: %d°\nĐộ cao: %d", 
                    hit and math.floor((hit.Position - cam.CFrame.Position).Magnitude) or "---",
                    DIRS[math.floor((deg + 22.5) / 45) % 8 + 1], math.floor(deg), math.floor(math.deg(math.asin(look.Y))),
                    root and math.floor(root.Position.Y) or 0)
                info.Visible = Config.BinoInfo ~= false
                local f = FILTERS[math.clamp(math.floor(cfg("BinoFilter", 1)), 1, #FILTERS)]
                if not effect then
                    effect = Instance.new("ColorCorrectionEffect")
                    effect.Name, effect.Parent = "YDI_BinoFilter", cam
                end
                effect.TintColor, effect.Saturation, effect.Contrast = f[2], f[3], f[4]
                effect.Brightness = cfg("BinoBright", 0) / 100
                for _, m in ipairs(marks) do
                    m.t.Text = math.floor((m.p.Position - cam.CFrame.Position).Magnitude) .. " stud"
                end
                -- rung tay: càng phóng to càng rung, bật chống rung thì đứng yên
                local shake = cfg("BinoShake", 30) / 100
                if Config.BinoStable ~= true and shake > 0 then
                    local t = os.clock()
                    local a = math.rad(0.8 * shake)
                    local nx, ny = math.noise(t * 1.4, 0.3, 0) * a, math.noise(0.6, t * 1.1, 0) * a
                    -- chỉ cộng phần chênh so với khung trước để góc nhìn không bị trôi
                    cam.CFrame = cam.CFrame * CFrame.Angles(nx - (bino.sx or nx), ny - (bino.sy or ny), 0)
                    bino.sx, bino.sy = nx, ny
                end
            end

            getgenv().YDI_TorchClear, getgenv().YDI_BinoClear = torch.clear, bino.clearMarks
            chute.cleanup = function() chute.reset() torch.clear() bino.clearMarks() bino.stopExtra() end
        end)()

        -- ===================== CHUNG =====================
        local items = {torch, bino, chute}
        local function stop(item)
            if item.pre then item.pre:Disconnect() item.pre = nil end
            if item.post then RunService:UnbindFromRenderStep(item.post) item.post = nil end
            if item.own then item.own:Destroy() item.own = nil end
            if item.joints then
                for _, j in pairs(item.joints) do
                    if j.Parent then j.Transform = CFrame.new() end
                end
                item.joints = nil
            end
            item.weld, item.held = nil, false
            item.reset()
        end
        local function start(item)
            local char = plr.Character
            if not char then return end
            stop(item)
            item.autoDone = nil
            item.held, item.joints = true, joints(char)
            local bag = getgenv().YDI_Bag
            local function begin()
                if not item.held or item.pre then return end
                local began = os.clock()
                item.pre = RunService.Stepped:Connect(function(_, dt)
                    if not char.Parent or item.tool.Parent ~= char then stop(item) return end
                    -- vừa cầm lên: tay chuyển dần sang tư thế cầm, không giật
                    local w = ease((os.clock() - began) / 0.35)
                    local j = item.joints
                    local before = {}
                    for key, joint in pairs(j) do before[key] = joint.Transform end
                    item.pose(char, j, dt)
                    if w < 1 then
                        for key, joint in pairs(j) do joint.Transform = before[key]:Lerp(joint.Transform, w) end
                    end
                end)
            end
            item.post = "YDIHold" .. item.key
            RunService:BindToRenderStep(item.post, Enum.RenderPriority.Camera.Value + 5, function(dt)
                if not gui.Parent then EX.destroy() return end
                if item.held and item.tool.Parent == char then item.update(char, dt) end
            end)
            if bag and bag.busy then bag.after(begin) else begin() end
        end
        local function remove(item)
            stop(item)
            if item.tool then item.tool:Destroy() end
            item.tool, item.handle = nil, nil
        end
        local function give(item, backpack)
            remove(item)
            local tool = Instance.new("Tool")
            tool.Name, tool.ToolTip, tool.CanBeDropped, tool.RequiresHandle = item.name, item.name, false, true
            item.handle = item.build(tool)
            item.tool = tool
            tool.Equipped:Connect(function() if item.tool == tool then start(item) end end)
            tool.Unequipped:Connect(function() if item.tool == tool then stop(item) end end)
            tool.Parent = backpack
        end

        function EX.destroy()
            if EX.dead then return end
            EX.dead = true
            for _, item in ipairs(items) do remove(item) end
            if chute.cleanup then chute.cleanup() end
            if screen then screen:Destroy() end
        end

        torch.btn = makeTool("Torch", "CHÂM\nLỬA", 0.66, 0.66, {textSize = 12, onTap = function() torch.press() end})
        bino.btn = makeTool("BinoView", "NHÌN\nXA", 0.80, 0.42, {textSize = 12, onTap = function() bino.toggle() end})
        local zoomIn = makeTool("BinoIn", "+", 0.90, 0.36, {textSize = 30, size = 56, onTap = function() bino.step(1) end})
        local zoomOut = makeTool("BinoOut", "−", 0.90, 0.50, {textSize = 30, size = 56, onTap = function() bino.step(-1) end})
        chute.btn = makeTool("Chute", "BUNG\nDÙ", 0.66, 0.42, {textSize = 12, onTap = function() chute.press() end})
        local dive = makeTool("ChuteDive", "LAO\nNHANH", 0.66, 0.28, {textSize = 11, size = 64,
            onHold = function() chute.dive(true) end, onRelease = function() chute.dive(false) end})
        local tThrow = makeTool("TorchThrow", "NÉM", 0.54, 0.66, {textSize = 12, size = 60, onTap = function() torch.throw() end})
        local tPlant = makeTool("TorchPlant", "CẮM", 0.54, 0.80, {textSize = 12, size = 60, onTap = function() torch.plant() end})
        local tColor = makeTool("TorchColorBtn", "MÀU\nLỬA", 0.66, 0.80, {textSize = 11, size = 60, onTap = function() torch.nextColor() end})
        local bMark = makeTool("BinoMark", "ĐÁNH\nDẤU", 0.80, 0.28, {textSize = 11, size = 60, onTap = function() bino.mark() end})
        local bFilter = makeTool("BinoLens", "LỌC\nKÍNH", 0.80, 0.56, {textSize = 11, size = 60, onTap = function() bino.nextFilter() end})
        EX.buttons = {torch.btn, bino.btn, zoomIn, zoomOut, chute.btn, dive, tThrow, tPlant, tColor, bMark, bFilter}
        function EX.refresh(ed)
            torch.btn.Visible = Config.TorchOn ~= false and (torch.held == true or ed)
            bino.btn.Visible = Config.BinoOn ~= false and (bino.held == true or ed)
            local z = Config.BinoOn ~= false and (bino.looking or ed)
            zoomIn.Visible, zoomOut.Visible = z, z
            bMark.Visible, bFilter.Visible = z, z
            local c = Config.ChuteOn ~= false and (chute.held == true or ed)
            chute.btn.Visible, dive.Visible = c, c
            local t = Config.TorchOn ~= false and (torch.held == true or ed)
            tThrow.Visible, tPlant.Visible, tColor.Visible = t, t, t
        end

        task.spawn(function()
            while not EX.dead and gui.Parent do
                local backpack = plr:FindFirstChildOfClass("Backpack")
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                for _, item in ipairs(items) do
                    local t = item.tool
                    local have = t and t.Parent and (t.Parent == backpack or t.Parent == char)
                    if Config[item.key] == false then
                        if t then remove(item) end
                    elseif have and item.style and item.built ~= item.style() and backpack and hum then
                        local held = t.Parent == char
                        pcall(give, item, backpack)
                        if held and item.tool then hum:EquipTool(item.tool) end
                    elseif not have and backpack and hum and hum.Health > 0 then
                        local ok, err = pcall(give, item, backpack)
                        if not ok then warn("[vật phẩm] " .. tostring(err)) end
                    end
                end
                task.wait(0.5)
            end
        end)
    end)()


    -- ===== nút mở menu vật phẩm (kéo được trong chế độ Di chuyển nút) =====
    local menuBtn = makeTool("ItemMenu", "ITEM", 0.08, 0.35, {textSize = 14, size = 56, onTap = function()
        local f = getgenv().YDI_ToggleItemMenu
        if f then f() end
    end})

    local lastStyleKey
    local function applyOuterStyle(ed)
        local thick = math.clamp(tonumber(Config.OuterRingThick) or 3, 0.5, 10)
        local rtrans = math.clamp((tonumber(Config.OuterRingTrans) or 60) / 100, 0, 1)
        local key = thick .. "|" .. rtrans .. "|" .. fillOff() .. "|" .. tostring(ed)
        if key == lastStyleKey then return end
        lastStyleKey = key
        refreshIcons()
        for _, r in ipairs(styleRefs) do
            local b, st = r[1], r[2]
            if b and b.Parent and st and st.Parent then
                b.BackgroundColor3 = Color3.new(0, 0, 0)
                st.Thickness = thick
                st.Transparency = rtrans
                st.Color = Color3.fromRGB(205, 206, 210)
                if b == NV.btn then NV.paint()
                elseif b == getgenv().YDI_Flash.btn then getgenv().YDI_Flash.paint()
                else b.BackgroundTransparency = fillOff() end
            end
        end
    end

    RunService:BindToRenderStep("YDICamTools", Enum.RenderPriority.Camera.Value + 1, function()
        local ed = editing()
        gui.DisplayOrder = ed and 100000 or 9000
        local outer = Config.OuterBtns ~= false
        local showNight = Config.NightBtn == true and (NV.worn or NV.on or ed)
        applyOuterStyle(ed)
        menuBtn.Visible = true -- luôn hiện để mở lại menu
        backBtn.Visible = outer and Config.BackpackBtn ~= false
        local bag = getgenv().YDI_Bag
        if bag and bag.btn and bag.btn.Parent then bag.btn.Visible = outer and bag.worn() end
        NV.btn.Visible = showNight
        getgenv().YDI_Extra.refresh(ed)
        for _, b in ipairs(getgenv().YDI_Extra.buttons) do
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then st.Color = ed and EDIT_COLOR or WHITE end
        end
        local flash = getgenv().YDI_Flash
        flash.btn.Visible = Config.FlashBtn == true and (flash.equipped or ed)
        if flash.hudRefresh then flash.hudRefresh(ed) end
        for n, m in pairs(moveFrames) do
            local tb = toolBtns[n]
            local show = ed and tb ~= nil and tb.Visible
            local sel = show and selName == n
            m[1].Visible = show == true
            m[2].Thickness = sel and 5 or 2.5
            m[3].Visible = sel == true
        end
        if not ed and selName then selName = nil; notifySel() end
        for _, o in ipairs({menuBtn, NV.btn, backBtn, flash.btn, bag and bag.btn}) do
            local st = o:FindFirstChildOfClass("UIStroke")
            if st then st.Color = ed and EDIT_COLOR or WHITE end
        end
        if not showNight and NV.on then NV.stop() end
    end)
    getgenv().YDI_ApplyFont(gui)
end)()

-- ===================== THẤY THÂN (góc nhìn thứ nhất, lấy từ emote_animation_r15) =====================
;(function()
    local RunService = game:GetService("RunService")
    local player = game:GetService("Players").LocalPlayer
    local TORSO = { UpperTorso = true, LowerTorso = true, Torso = true }
    local LEGS = { LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true,
        RightLowerLeg = true, RightFoot = true, ["Left Leg"] = true, ["Right Leg"] = true }
    -- chỉ ẩn đầu và phụ kiện đội trên đầu, còn lại (quần áo, phụ kiện thân) đều thấy
    local HEAD_ATTACHMENTS = { HatAttachment = true, HairAttachment = true,
        FaceFrontAttachment = true, FaceCenterAttachment = true }
    local function isHeadAccessory(acc)
        local handle = acc:FindFirstChild("Handle")
        if not handle then return false end
        for _, a in ipairs(handle:GetChildren()) do
            if a:IsA("Attachment") and HEAD_ATTACHMENTS[a.Name] then return true end
        end
        return false
    end

    local active = nil -- Humanoid đang được điều khiển
    local shown = nil -- nhân vật đang được hiện thân
    local turner, turnAtt -- bộ xoay người mượt
    local eye = nil -- vị trí mắt so với thân (đã làm mượt, không nhấp theo bước chân)
    local function release()
        if active and active.Parent then active.AutoRotate = true end
        active, eye = nil, nil
        if turner then turner:Destroy() turner = nil end
        if turnAtt then turnAtt:Destroy() turnAtt = nil end
    end
    -- chỉ đụng tới thân và phụ kiện: đồ cầm tay, kính, ba lô... do phần riêng của chúng lo
    local function eachBodyPart(ch, fn)
        for _, c in ipairs(ch:GetChildren()) do
            if c:IsA("BasePart") then
                fn(c, nil)
            elseif c:IsA("Accessory") then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then fn(p, c) end
                end
            end
        end
    end
    local function restore(first)
        if not shown then return end
        local v = first and 1 or 0
        eachBodyPart(shown, function(p) p.LocalTransparencyModifier = v end)
        shown = nil
    end

    pcall(function() RunService:UnbindFromRenderStep("YDISeeBody") end)
    -- chạy ngay sau camera mặc định, trước đèn pin / ống nhòm để chúng tính theo góc nhìn mới
    RunService:BindToRenderStep("YDISeeBody", Enum.RenderPriority.Camera.Value + 1, function(dt)
        local ch = player.Character
        local head = ch and ch:FindFirstChild("Head")
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not (head and root and hum and cam) then return release() end
        local first = cam.CameraType == Enum.CameraType.Custom
            and (cam.CFrame.Position - cam.Focus.Position).Magnitude < 1.5
        -- đang nhìn qua ống nhòm thì tạm tắt để tay không che màn hình
        if not (Config.SeeBody and first and hum.Health > 0) or getgenv().YDI_BinoLooking then
            release()
            restore(first)
            return
        end

        shown = ch
        eachBodyPart(ch, function(part, acc)
            local hide = part == head or (acc ~= nil and isHeadAccessory(acc))
            if Config.HideLower and part.Parent == ch and (TORSO[part.Name] or LEGS[part.Name]) then
                hide = true
            end
            part.LocalTransparencyModifier = hide and 1 or 0
        end)

        local look = cam.CFrame.LookVector
        local yaw = math.atan2(-look.X, -look.Z)
        local pitch = math.asin(math.clamp(look.Y, -1, 1))

        -- xoay màn hình thì cả người xoay theo
        if not (hum.Sit or hum.PlatformStand) then
            active = hum
            hum.AutoRotate = false
            if not (turner and turner.Parent == root) then
                if turner then turner:Destroy() end
                if turnAtt then turnAtt:Destroy() end
                turnAtt = Instance.new("Attachment")
                turnAtt.Name = "YDI_TurnAtt"
                turnAtt.Parent = root
                turner = Instance.new("AlignOrientation")
                turner.Mode = Enum.OrientationAlignmentMode.OneAttachment
                turner.Attachment0 = turnAtt
                turner.RigidityEnabled = true
                turner.Parent = root
            end
            turner.CFrame = CFrame.Angles(0, yaw, 0)
            turner.Enabled = true
        elseif turner then
            turner.Enabled = false
        end

        -- vị trí mắt: cúi xuống thì nghiêng ra trước
        local lean = math.max(0, -pitch) / math.rad(80) * 0.7
        local target = root.CFrame:PointToObjectSpace(head.Position)
        eye = eye and eye:Lerp(target, 1 - math.exp(-8 * dt)) or target
        local eyeWorld = root.Position + CFrame.Angles(0, yaw, 0) * eye
        local pos = (CFrame.new(eyeWorld) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -lean)
            * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, -0.5)).Position
        cam.CFrame = cam.CFrame.Rotation + pos
    end)

    getgenv().YDI_SeeBodyStop = function()
        pcall(function() RunService:UnbindFromRenderStep("YDISeeBody") end)
        release()
        local cam = workspace.CurrentCamera
        restore(cam ~= nil and (cam.CFrame.Position - cam.Focus.Position).Magnitude < 1.5)
    end
end)()

-- ===================== FOV =====================
;(function()
    local RunService = game:GetService("RunService")
    local original = nil -- FOV của game trước khi bật
    local function restore()
        local cam = workspace.CurrentCamera
        if original and cam then cam.FieldOfView = original end
        original = nil
    end
    pcall(function() RunService:UnbindFromRenderStep("YDIFov") end)
    RunService:BindToRenderStep("YDIFov", Enum.RenderPriority.Camera.Value + 1, function()
        local cam = workspace.CurrentCamera
        if not cam or getgenv().YDI_BinoFov then return end -- đang dùng ống nhòm thì để ống nhòm lo
        if not Config.FovOn then return restore() end
        original = original or cam.FieldOfView
        cam.FieldOfView = math.clamp(tonumber(Config.FovValue) or 90, 30, 120)
    end)
    getgenv().YDI_FovStop = function()
        pcall(function() RunService:UnbindFromRenderStep("YDIFov") end)
        restore()
    end
end)()

getgenv().YDI_ItemCleanup = function()
    if getgenv().YDI_FovStop then pcall(getgenv().YDI_FovStop) end
    if getgenv().YDI_SeeBodyStop then pcall(getgenv().YDI_SeeBodyStop) end
    pcall(function() game:GetService("RunService"):UnbindFromRenderStep("YDICamTools") end)
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    for _, o in ipairs(parent:GetChildren()) do
        if o.Name:sub(1, 9) == "7yd7item_" then o:Destroy() end
    end
end
