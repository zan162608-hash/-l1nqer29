-- 1. Запуск оригинального хаба
loadstring(game:HttpGet('https://raw.githubusercontent.com/thunderXhub/ThunderXHUB/refs/heads/main/loader'))()

-- 2. Ожидание загрузки интерфейса в игру
task.wait(4)

-- 3. Функция автоматической подмены текста и цвета
local function modifyUI()
    -- Ищем меню в CoreGui (или PlayerGui, если оно там)
    local targets = {game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")}
    
    for _, folder in pairs(targets) do
        if folder then
            for _, object in pairs(folder:GetDescendants()) do
                
                -- Меняем название хаба
                if object:IsA("TextLabel") and (object.Text:find("THUNDERHUB MM2") or object.Text:find("THUNDER")) then
                    object.Text = "TopScripts1488 🎃" -- Эмодзи можно убрать или оставить по желанию
                end
                
                -- Меняем авторов скрипта
                if object:IsA("TextLabel") and (object.Text:find("BOboDA") or object.Text:find("Zepr")) then
                    object.Text = "by @l1nqer29"
                end
                
                -- Перекрашиваем оранжевые/желтые элементы интерфейса в красный
                -- Проверяем цвет фона (Frame), текста (TextLabel) и иконок (ImageLabel)
                if object:IsA("Frame") or object:IsA("TextLabel") or object:IsA("ImageLabel") then
                    
                    -- Проверка на желтый/оранжевый оттенок (высокий R и G, низкий B)
                    local bg = object.BackgroundColor3
                    if bg.R > 0.5 and bg.G > 0.3 and bg.B < 0.3 then
                        object.BackgroundColor3 = Color3.fromRGB(180, 0, 0) -- Темно-красный для кнопок/вкладок
                    end
                    
                    if object:IsA("TextLabel") then
                        local txtColor = object.TextColor3
                        if txtColor.R > 0.5 and txtColor.G > 0.3 and txtColor.B < 0.3 then
                            object.TextColor3 = Color3.fromRGB(255, 40, 40) -- Ярко-красный текст
                        end
                    end
                    
                    if object:IsA("ImageLabel") then
                        local imgColor = object.ImageColor3
                        if imgColor.R > 0.5 and imgColor.G > 0.3 and imgColor.B < 0.3 then
                            object.ImageColor3 = Color3.fromRGB(255, 40, 40) -- Красные иконки
                        end
                    end
                    
                end
            end
        end
    end
end

-- Безопасный запуск, чтобы скрипт не вылетел в случае ошибки
pcall(modifyUI)
