# Neron H3 Full Pipeline (ComfyUI)

Готовый рабочий процесс ComfyUI: **картинка + идея → автопромт (локальная LLM) → видео со звуком на MiniMax H3 → чистка/грейдинг кадров → сборка MP4**.

В репозитории только те ноды, которые реально участвуют в этом workflow. Весь лишний Audio Studio, второй автопромтер и прочие ноды выкинуты.

---

## Что внутри

```
Neron_H3_Full_Pipeline/
├── workflows/
│   └── Neron_H3_Full_Pipeline.json   ← граф (перетащить в ComfyUI)
├── custom_nodes/
│   ├── neron_h3_engine_v2/           🎥 Neron H3 Engine v2, 🎨 Neron H3 LoRA Stack v2
│   ├── neron_autoprompter_studio/    🎬 AutoPrompter + камера (один автопромтер; LLM-бэкенд внутри)
│   ├── neron_clarity_studio/         🎛 Neron Clarity — Main, 🎞 Neron Clarity — Frames
│   ├── neron_video_combine/          Neron Video Combine (только сборка MP4)
│   └── NeronTheme/                   🎨 Neron Theme (оформление холста)
├── install.bat
├── requirements.txt
└── README.md
```

### Ноды рабочего процесса

| Нода на холсте | Класс | Пак |
|---|---|---|
| 🎥 Neron H3 Engine v2 | `NeronH3EngineV2` | `neron_h3_engine_v2` |
| 🎨 Neron H3 LoRA Stack v2 | `NeronH3LoraStackV2` | `neron_h3_engine_v2` |
| 🎬 AutoPrompter + камера | `NeronAutoPrompterStudioV2` | `neron_autoprompter_studio` |
| 🎛 Neron Clarity — основной блок / Main | `NeronClarityMain` | `neron_clarity_studio` |
| 🎞 Neron Clarity — кадры / Frames | `NeronFrameGrade` | `neron_clarity_studio` |
| Neron Video Combine | `NeronVideoCombine` | `neron_video_combine` |
| Neron Theme 🎨 | `NeronThemeStudio` | `NeronTheme` |
| Промт | `CR Prompt Text` | сторонняя: [Comfyroll](https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes) |
| Load Image / PreviewAny / Save Image (Advanced) | встроенные | ядро ComfyUI |

> `CR Prompt Text` — из чужого пака Comfyroll, он не лежит в репозитории; `install.bat` скачивает его автоматически.
> Все остальные ноды — из папок выше; в `neron_autoprompter_studio` встроен внутренний LLM-бэкенд, поэтому отдельного пакета «диалог» нет и в меню ровно один автопромтер.

---

## Установка

1. Возьмите папку `Neron_H3_Full_Pipeline` из репозитория [neron5480-cell/neron43](https://github.com/neron5480-cell/neron43) (или `git clone` всего репозитория).
2. Запустите **`install.bat`** из папки `Neron_H3_Full_Pipeline` и укажите путь к своей папке `ComfyUI` (той, где лежит `custom_nodes`).
   Скрипт скопирует ноды, скачает Comfyroll и поставит зависимости.
   *Вручную:* скопируйте всё из `custom_nodes/` в `ComfyUI/custom_nodes/`, склонируйте Comfyroll туда же и выполните `pip install -r requirements.txt` в Python вашего ComfyUI.
3. Перезапустите ComfyUI.
4. Перетащите `workflows/Neron_H3_Full_Pipeline.json` на холст.
5. В **Load Image** загрузите свою картинку (первый кадр), в ноде **Промт** напишите идею ролика — и запускайте.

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

Системный промт `H3_NSFW_Engine 1.txt` лежит в `custom_nodes/neron_autoprompter_studio/prompts/`.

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
