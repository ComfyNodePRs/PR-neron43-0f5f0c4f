# Neron H3 Full Pipeline (ComfyUI)

Готовый рабочий процесс ComfyUI: **картинка + идея → автопромт (локальная LLM) → видео со звуком на MiniMax H3 → чистка/грейдинг кадров → сборка MP4**.

Всё собрано в один пакет для **ComfyUI Manager / Comfy Registry**: 5 паков нод + встроенная нода «Промт». Никаких лишних нод и сторонних паков (Comfyroll не нужен).

### Универсальные инструменты — не только для H3

Две ноды из пакета не привязаны к MiniMax H3 и пригодятся в любом процессе ComfyUI:

- **AutoPrompter + камера** (`NeronAutoPrompterStudioV2`) — универсальный генератор промтов: выберите любую GGUF-модель + `mmproj` и любой системный промт (свой `.txt` в `prompts/`), а готовый `STRING` подключайте к какому угодно движку — **MiniMax H3, Wan, LTX Video** и другим. Камера (движение, ракурс, план, объектив) тоже универсальная.
- **Neron Clarity — Main / Frames** (`NeronClarityMain`, `NeronFrameGrade`) — универсальная обработка видео: стабилизация, антимерцание, защита кожи, грейдинг по ключевым кадрам, обработка звука. Принимает любой батч кадров `IMAGE` (+ опционально `AUDIO`) от любого движка — **MiniMax H3, Wan, LTX Video** и др. Если движок отдаёт готовое видео, разложите его на кадры и звук (например, через Video Helper Suite / Get Video Components).

`Neron Video Combine`, `Neron Theme` и «Промт» тоже универсальны. К H3 привязаны только `Neron H3 Engine v2` и `LoRA Stack v2` — это генератор именно MiniMax H3.

---

## Установка

**Через ComfyUI Manager (рекомендуется):**

1. ComfyUI Manager → **Custom Nodes Manager** → найти **Neron H3 Full Pipeline** → **Install**.
2. Перезапустить ComfyUI.
3. Взять workflow `workflows/Neron_H3_Full_Pipeline.json` из [репозитория](https://github.com/neron5480-cell/neron43/tree/main/Neron_H3_Full_Pipeline) и перетащить на холст.

**Вручную:**

1. Скопируйте всю папку `Neron_H3_Full_Pipeline` в `ComfyUI/custom_nodes/` (или запустите `install.bat` и укажите путь к ComfyUI).
2. Установите зависимости: `pip install -r requirements.txt` в Python вашего ComfyUI.
3. Перезапустите ComfyUI и откройте `workflows/Neron_H3_Full_Pipeline.json`.
4. В **Load Image** загрузите свой первый кадр, в ноде **Промт** напишите идею ролика — и запускайте.

---

## Состав пакета

```
Neron_H3_Full_Pipeline/
├── __init__.py                     ← корень пакета: собирает все ноды + «Промт»
├── pyproject.toml                  ← метаданные Comfy Registry
├── workflows/
│   └── Neron_H3_Full_Pipeline.json
├── web/                            ← общий интерфейс всех нод (JS)
├── neron_h3_engine_v2/             🎥 Neron H3 Engine v2 + 🎨 H3 LoRA Stack v2
├── neron_autoprompter_studio/      🎬 AutoPrompter + камера (LLM-бэкенд внутри)
├── neron_clarity_studio/           🎛 Neron Clarity — Main + 🎞 Frames
├── neron_video_combine/            Neron Video Combine (только сборка MP4)
├── NeronTheme/                     🎨 Neron Theme
├── install.bat
├── requirements.txt
└── README.md
```

### Ноды

| Нода на холсте | Класс |
|---|---|
| 🎥 Neron H3 Engine v2 | `NeronH3EngineV2` |
| 🎨 Neron H3 LoRA Stack v2 | `NeronH3LoraStackV2` |
| 🎬 AutoPrompter + камера | `NeronAutoPrompterStudioV2` |
| 🎛 Neron Clarity — основной блок / Main | `NeronClarityMain` |
| 🎞 Neron Clarity — кадры / Frames | `NeronFrameGrade` |
| Neron Video Combine | `NeronVideoCombine` |
| Neron Theme 🎨 | `NeronThemeStudio` |
| Промт | `NeronPromptText` |
| Load Image / PreviewAny / Save Image (Advanced) | встроенные ноды ComfyUI |

> Отдельного пакета `neron_dialog_autoprompter` и второго автопромтера нет: в `neron_autoprompter_studio` встроен только LLM-бэкенд (llama.cpp + `NeronMultiImageLLM`), который нужен ноде «AutoPrompter + камера».

---

## Модели

### MiniMax H3 (видео + звук)

Официальные файлы — из <https://huggingface.co/Comfy-Org/MiniMax-H3>.
Турбо-LoRA — неофициальная, от авторов **lightx2v**: <https://huggingface.co/lightx2v/Minimax-h3-Turbo>.
Нода **Neron H3 Engine v2** умеет докачивать недостающие файлы сама (встроенный загрузчик), но их можно положить и вручную:

| Файл (как в рабочем процессе) | Папка `models/` | Размер | Источник |
|---|---|---|---|
| `minimax_h3_fl2va_pruned_int8_convrot.safetensors` | `diffusion_models` | 21.0 ГБ | Comfy-Org/MiniMax-H3 |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | `text_encoders` | 15.7 ГБ | Comfy-Org/MiniMax-H3 |
| `minimax_h3_video_vae_fp16.safetensors` | `vae` | 5.2 ГБ | Comfy-Org/MiniMax-H3 |
| `minimax_h3_audio_vae_fp32.safetensors` | `vae` | 0.6 ГБ | Comfy-Org/MiniMax-H3 |
| `minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors` | `loras` | ~2 ГБ | lightx2v/Minimax-h3-Turbo |

Прямая ссылка на турбо-LoRA:
`https://huggingface.co/lightx2v/Minimax-h3-Turbo/resolve/main/minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors`

Для официальных файлов Comfy-Org: `https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/<папка>/<имя файла>`.
Варианты полегче/потяжелее: `..._fp8_scaled`, `..._w6a8` (16 ГБ), `..._bf16` (40 ГБ) для диффузии; `qwen3vl_32b_minimax_h3_int8_convrot` для текстового энкодера; `minimax_h3_video_vae_int8_convrot` для VAE.

**Итого для стандартной сборки: ≈ 44.5 ГБ.**

### AutoPrompter (локальная LLM, GGUF)

Папка: `ComfyUI/models/LLM/`

| Файл | Размер |
|---|---|
| `Qwen3.5-9B-The-Defiant-Fable-Uncnr-Heretic-NEO-MAX-Q8_0.gguf` | 10.5 ГБ |
| `mmproj-F16.gguf` (зрение — чтобы LLM видела первый кадр) | 0.9 ГБ |

Источник: <https://huggingface.co/DavidAU/Qwen3.5-9B-The-Defiant-Fable-Uncensored-Heretic-NEO-IMATRIX-MAX-MTP-GGUF>.
Подойдёт любая vision-модель в GGUF с её `mmproj` — выберите её в ноде AutoPrompter.
Сервер **llama.cpp** (`llama-server`) AutoPrompter скачивает сам при первом запуске в `neron_autoprompter_studio/vendor/`.

Системный промт `H3_NSFW_Engine 1.txt` лежит в `neron_autoprompter_studio/prompts/`.

---

## Требования

- ComfyUI (свежая версия, с поддержкой MiniMax H3 в ядре).
- NVIDIA GPU; MiniMax H3 — тяжёлая модель, рассчитывайте на 24 ГБ+ видеопамяти и 64 ГБ+ ОЗУ (ноды выгружают модели между шагами).
- Windows (llama.cpp для AutoPrompter скачивается под Windows/CUDA).

---

## Как работает

1. **Load Image** — первый кадр. **Промт** — идея сцены (можно по секундам).
2. **AutoPrompter + камера** — локальная LLM смотрит на кадр и превращает идею в подробный промт для H3; камеру (движение, ракурс, план, объектив) можно задать или оставить «Авто». Готовый текст видно в **PreviewAny**.
3. **Neron H3 Engine v2** (+ **LoRA Stack**) — генерирует видео и звук (по умолчанию Turbo, 10 с, 1344×768).
4. **Neron Clarity** — стабилизация, антимерцание, защита кожи, обработка звука; **Clarity — кадры** задаёт грейдинг по ключевым кадрам.
5. **Neron Video Combine** — собирает MP4 со звуком; **Save Image (Advanced)** сохраняет последний кадр (удобно для продолжения ролика).
