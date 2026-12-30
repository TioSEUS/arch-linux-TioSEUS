-- Layout do PC do TioSEUS (2 monitores).
-- ⚠️ IMPORTANTE: Os nomes das saídas (HDMI-A-1, DP-3) são ESPECÍFICOS do hardware do TioSEUS.
-- Para usar no seu PC: rode `hyprctl monitors` e substitua pelos nomes das SUAS saídas.
-- Exemplo: output = "HDMI-A-1" → output = "eDP-1" (notebook) ou "DP-1", "HDMI-1", etc.
-- O primeiro monitor (output = "") pega a tela principal automaticamente.

hl.monitor({ output = "",         mode = "highrr",        position = "auto",   scale = "auto" })
hl.monitor({ output = "HDMI-A-1", mode = "1600x900@75",   position = "0x100",  scale = 1 })
hl.monitor({ output = "DP-3",     mode = "2560x1440@165", position = "1600x0", scale = 1 })