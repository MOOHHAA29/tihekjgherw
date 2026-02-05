-- ضع هذا السكربت في StarterPlayer > StarterCharacterScripts
-- LocalScript للتحكم بنظام الاستهداف

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- ⚙️ الإعدادات - يمكنك تغييرها
local MAX_DISTANCE = 100 -- المسافة القصوى لاستهداف اللاعب (Studs)
local ACTIVATE_KEY = Enum.KeyCode.R -- المفتاح المستخدم للاستهداف
local TOGGLE_GUI_KEY = Enum.KeyCode.F4 -- المفتاح لإخفاء/إظهار الواجهة

-- متغيرات عامة
local isSystemEnabled = nil
local mainFrame = nil
local selectedPlayer = nil -- اللاعب المحدد حالياً
local selectionHighlight = nil -- التأثير البصري للتحديد

-- 🎯 دالة للعثور على أقرب لاعب لموقع الماوس
local function getClosestPlayerToMouse()
	local camera = workspace.CurrentCamera
	local mouseRay = camera:ScreenPointToRay(mouse.X, mouse.Y)

	local rayOrigin = mouseRay.Origin
	local rayDirection = mouseRay.Direction * MAX_DISTANCE

	local closestPlayer = nil
	local closestDistance = math.huge

	-- البحث عن جميع اللاعبين
	for _, otherPlayer in pairs(Players:GetPlayers()) do
		-- تجاهل اللاعب نفسه
		if otherPlayer ~= player and otherPlayer.Character then
			local character = otherPlayer.Character
			local humanoid = character:FindFirstChild("Humanoid")
			local rootPart = character:FindFirstChild("HumanoidRootPart")

			-- التأكد من وجود Humanoid و RootPart
			if humanoid and humanoid.Health > 0 and rootPart then
				-- حساب المسافة بين اللاعب وموقع الماوس في العالم
				local targetPosition = rootPart.Position
				local playerPosition = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

				if playerPosition then
					local distanceFromPlayer = (targetPosition - playerPosition.Position).Magnitude

					-- التحقق من أن اللاعب المستهدف ضمن المدى
					if distanceFromPlayer <= MAX_DISTANCE then
						-- حساب أقرب نقطة على خط الرؤية (Ray)
						local vectorToTarget = targetPosition - rayOrigin
						local dotProduct = vectorToTarget:Dot(rayDirection.Unit)

						-- التأكد من أن الهدف أمام الكاميرا
						if dotProduct > 0 then
							local closestPoint = rayOrigin + rayDirection.Unit * dotProduct
							local distanceToRay = (targetPosition - closestPoint).Magnitude

							-- اختيار أقرب لاعب لخط الرؤية
							if distanceToRay < closestDistance then
								closestDistance = distanceToRay
								closestPlayer = otherPlayer
							end
						end
					end
				end
			end
		end
	end

	return closestPlayer
end

-- ✨ دالة لإضافة تأثير بصري على اللاعب المحدد
local function addSelectionHighlight(targetPlayer)
	-- إزالة التأثير القديم إن وجد
	if selectionHighlight then
		selectionHighlight:Destroy()
		selectionHighlight = nil
	end

	if targetPlayer and targetPlayer.Character then
		selectionHighlight = Instance.new("Highlight")
		selectionHighlight.Name = "TargetSelection"
		selectionHighlight.FillColor = Color3.fromRGB(255, 255, 0) -- أصفر
		selectionHighlight.OutlineColor = Color3.fromRGB(255, 200, 0)
		selectionHighlight.FillTransparency = 0.5
		selectionHighlight.OutlineTransparency = 0
		selectionHighlight.Parent = targetPlayer.Character
	end
end

-- 🗑️ دالة لإزالة تأثير التحديد
local function removeSelectionHighlight()
	if selectionHighlight then
		selectionHighlight:Destroy()
		selectionHighlight = nil
	end
	selectedPlayer = nil
end

-- 🔥 دالة تنفيذ الاستهداف (يمكنك تعديلها حسب حاجتك)
local function onPlayerTargeted(targetPlayer)
	if not targetPlayer or not targetPlayer.Character then return end

	local targetHumanoid = targetPlayer.Character:FindFirstChild("Humanoid")
	local targetRootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart")

	if targetHumanoid and targetRootPart then
		-- 🎯 هنا يمكنك تنفيذ ما تريد على اللاعب المستهدف
		print("تم استهداف اللاعب: " .. targetPlayer.Name)

		-- مثال: إلحاق ضرر (قم بتفعيله إذا أردت)
		-- targetHumanoid:TakeDamage(10)

		-- مثال: دفع اللاعب
		-- local direction = (targetRootPart.Position - player.Character.HumanoidRootPart.Position).Unit
		-- targetRootPart.AssemblyLinearVelocity = direction * 50 + Vector3.new(0, 20, 0)
	end
end

-- 🎨 إنشاء واجهة التحكم بالمدى
local function createControlGUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TargetingControlGUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player.PlayerGui

	-- الإطار الرئيسي
	mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 300, 0, 150)
	mainFrame.Position = UDim2.new(0, 10, 0, 10)
	mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	mainFrame.BorderSizePixel = 2
	mainFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
	mainFrame.Active = true
	mainFrame.Draggable = true -- تفعيل السحب
	mainFrame.Parent = screenGui

	-- إضافة UICorner للإطار
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame

	-- العنوان
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(0.7, 0, 0, 30)
	title.Position = UDim2.new(0, 0, 0, 5)
	title.BackgroundTransparency = 1
	title.Text = "🎯 التحكم بالمدى"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 18
	title.Font = Enum.Font.GothamBold
	title.Parent = mainFrame

	-- زر التشغيل/الإيقاف
	local toggleButton = Instance.new("TextButton")
	toggleButton.Name = "ToggleButton"
	toggleButton.Size = UDim2.new(0, 70, 0, 25)
	toggleButton.Position = UDim2.new(1, -80, 0, 7)
	toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
	toggleButton.BorderSizePixel = 0
	toggleButton.Text = "مفعل ✓"
	toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleButton.TextSize = 14
	toggleButton.Font = Enum.Font.GothamBold
	toggleButton.Parent = mainFrame

	local toggleCorner = Instance.new("UICorner")
	toggleCorner.CornerRadius = UDim.new(0, 6)
	toggleCorner.Parent = toggleButton

	-- حالة النظام
	local systemEnabled = true

	-- دالة تبديل التشغيل/الإيقاف
	toggleButton.MouseButton1Click:Connect(function()
		systemEnabled = not systemEnabled
		if systemEnabled then
			toggleButton.Text = "مفعل ✓"
			toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
		else
			toggleButton.Text = "معطل ✗"
			toggleButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
		end
	end)

	-- نص المسافة الحالية
	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.Name = "DistanceLabel"
	distanceLabel.Size = UDim2.new(1, -20, 0, 25)
	distanceLabel.Position = UDim2.new(0, 10, 0, 45)
	distanceLabel.BackgroundTransparency = 1
	distanceLabel.Text = "المسافة: " .. MAX_DISTANCE .. " Studs"
	distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	distanceLabel.TextSize = 16
	distanceLabel.Font = Enum.Font.Gotham
	distanceLabel.TextXAlignment = Enum.TextXAlignment.Left
	distanceLabel.Parent = mainFrame

	-- شريط التحكم (Slider)
	local sliderBack = Instance.new("Frame")
	sliderBack.Name = "SliderBackground"
	sliderBack.Size = UDim2.new(1, -40, 0, 8)
	sliderBack.Position = UDim2.new(0, 20, 0, 80)
	sliderBack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	sliderBack.BorderSizePixel = 0
	sliderBack.Parent = mainFrame

	local sliderCorner = Instance.new("UICorner")
	sliderCorner.CornerRadius = UDim.new(0, 4)
	sliderCorner.Parent = sliderBack

	-- شريط التعبئة
	local sliderFill = Instance.new("Frame")
	sliderFill.Name = "SliderFill"
	sliderFill.Size = UDim2.new(0.5, 0, 1, 0) -- 50% كبداية
	sliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	sliderFill.BorderSizePixel = 0
	sliderFill.Parent = sliderBack

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = sliderFill

	-- زر التحكم
	local sliderButton = Instance.new("TextButton")
	sliderButton.Name = "SliderButton"
	sliderButton.Size = UDim2.new(0, 20, 0, 20)
	sliderButton.Position = UDim2.new(0.5, -10, 0.5, -10)
	sliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sliderButton.BorderSizePixel = 0
	sliderButton.Text = ""
	sliderButton.Parent = sliderBack

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(1, 0)
	buttonCorner.Parent = sliderButton

	-- أزرار + و -
	local minusButton = Instance.new("TextButton")
	minusButton.Name = "MinusButton"
	minusButton.Size = UDim2.new(0, 30, 0, 30)
	minusButton.Position = UDim2.new(0, 10, 0, 105)
	minusButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	minusButton.BorderSizePixel = 0
	minusButton.Text = "-"
	minusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	minusButton.TextSize = 24
	minusButton.Font = Enum.Font.GothamBold
	minusButton.Parent = mainFrame

	local minusCorner = Instance.new("UICorner")
	minusCorner.CornerRadius = UDim.new(0, 6)
	minusCorner.Parent = minusButton

	local plusButton = Instance.new("TextButton")
	plusButton.Name = "PlusButton"
	plusButton.Size = UDim2.new(0, 30, 0, 30)
	plusButton.Position = UDim2.new(1, -40, 0, 105)
	plusButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
	plusButton.BorderSizePixel = 0
	plusButton.Text = "+"
	plusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	plusButton.TextSize = 24
	plusButton.Font = Enum.Font.GothamBold
	plusButton.Parent = mainFrame

	local plusCorner = Instance.new("UICorner")
	plusCorner.CornerRadius = UDim.new(0, 6)
	plusCorner.Parent = plusButton

	-- متغيرات للتحكم
	local MIN_DISTANCE = 10
	local MAX_DISTANCE_LIMIT = 1000
	local dragging = false

	-- دالة تحديث المسافة
	local function updateDistance(percentage)
		percentage = math.clamp(percentage, 0, 1)
		MAX_DISTANCE = MIN_DISTANCE + (MAX_DISTANCE_LIMIT - MIN_DISTANCE) * percentage
		distanceLabel.Text = "المسافة: " .. math.floor(MAX_DISTANCE) .. " Studs"
		sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
		sliderButton.Position = UDim2.new(percentage, -10, 0.5, -10)
	end

	-- أزرار + و -
	minusButton.MouseButton1Click:Connect(function()
		local currentPercentage = (MAX_DISTANCE - MIN_DISTANCE) / (MAX_DISTANCE_LIMIT - MIN_DISTANCE)
		updateDistance(math.max(0, currentPercentage - 0.05))
	end)

	plusButton.MouseButton1Click:Connect(function()
		local currentPercentage = (MAX_DISTANCE - MIN_DISTANCE) / (MAX_DISTANCE_LIMIT - MIN_DISTANCE)
		updateDistance(math.min(1, currentPercentage + 0.05))
	end)

	-- أحداث السحب
	sliderButton.MouseButton1Down:Connect(function()
		dragging = true
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		if dragging then
			local mousePos = UserInputService:GetMouseLocation().X
			local sliderPos = sliderBack.AbsolutePosition.X
			local sliderSize = sliderBack.AbsoluteSize.X
			local percentage = (mousePos - sliderPos) / sliderSize
			updateDistance(percentage)
		end
	end)

	-- الضغط على الشريط مباشرة
	sliderBack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local mousePos = input.Position.X
			local sliderPos = sliderBack.AbsolutePosition.X
			local sliderSize = sliderBack.AbsoluteSize.X
			local percentage = (mousePos - sliderPos) / sliderSize
			updateDistance(percentage)
			dragging = true
		end
	end)

	-- تعيين القيمة الابتدائية
	updateDistance(0.1) -- 10% من الحد الأقصى (حوالي 100 studs)

	-- إرجاع حالة النظام
	isSystemEnabled = function()
		return systemEnabled
	end
end

-- تفعيل واجهة التحكم
createControlGUI()

-- ⌨️ الاستماع لضغطة المفتاح R
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end -- تجاهل إذا كان في واجهة UI

	-- زر F4 لإخفاء/إظهار الواجهة
	if input.KeyCode == TOGGLE_GUI_KEY then
		if mainFrame then
			mainFrame.Visible = not mainFrame.Visible
			if mainFrame.Visible then
				print("✅ تم إظهار الواجهة")
			else
				print("⚠️ تم إخفاء الواجهة")
			end
		end
		return
	end

	-- زر R للاستهداف (نظام الخطوتين)
	if input.KeyCode == ACTIVATE_KEY then
		-- التحقق من تفعيل النظام
		if not isSystemEnabled or not isSystemEnabled() then
			print("⚠️ النظام معطل حالياً!")
			return
		end

		-- الخطوة 1: إذا لم يكن هناك لاعب محدد، حدد لاعب
		if not selectedPlayer then
			local targetPlayer = getClosestPlayerToMouse()

			if targetPlayer then
				selectedPlayer = targetPlayer
				addSelectionHighlight(targetPlayer)
				print("🎯 تم تحديد اللاعب: " .. targetPlayer.Name .. " (اضغط R مرة أخرى للتأكيد)")
			else
				print("❌ لا يوجد لاعب في المدى!")
			end

			-- الخطوة 2: إذا كان هناك لاعب محدد، نفذ الاستهداف
		else
			local targetPlayer = selectedPlayer
			removeSelectionHighlight()

			-- التأكد من أن اللاعب المحدد لا يزال موجوداً
			if targetPlayer and targetPlayer.Character then
				onPlayerTargeted(targetPlayer)
				print("✅ تم تنفيذ الاستهداف على: " .. targetPlayer.Name)
			else
				print("❌ اللاعب المحدد لم يعد موجوداً!")
			end
		end
	end
end)

print("✅ نظام الاستهداف جاهز!")
print("🎮 اضغط R لتحديد لاعب، ثم اضغط R مرة أخرى للتأكيد")
print("🔧 اضغط F4 لإخفاء/إظهار الواجهة")

-- 🧹 تنظيف التحديد عند موت اللاعب المحدد أو مغادرته
Players.PlayerRemoving:Connect(function(removedPlayer)
	if selectedPlayer == removedPlayer then
		removeSelectionHighlight()
		print("⚠️ اللاعب المحدد غادر اللعبة")
	end
end)

-- تنظيف التحديد عند موت اللاعب المحدد
game:GetService("RunService").Heartbeat:Connect(function()
	if selectedPlayer and selectedPlayer.Character then
		local humanoid = selectedPlayer.Character:FindFirstChild("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			removeSelectionHighlight()
			print("⚠️ اللاعب المحدد مات")
		end
	end
end)
