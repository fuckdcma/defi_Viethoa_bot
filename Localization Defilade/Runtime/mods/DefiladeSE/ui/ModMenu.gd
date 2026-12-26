extends CanvasLayer

# DefiladeSE — Tactical In-Game Mod Menu, Collapsible Mod Dock & Toast Overlay (Toggle: F9)
# Built-in multi-language UI (English, 简体中文, 한국어, Türkçe) with CJK SystemFont fallback (v1.3.0).

const _LANG_CODES := ["auto", "en", "zh", "ko", "tr"]
const _LANG_LABELS := ["Auto", "EN", "简体中文", "한국어", "TR"]
const _BP_MODES := ["auto", "one", "two"]
const _MOD_BP_MODES := ["", "works", "one"]

const _I18N := {
	"en": {
		"title": "DEFILADE SCRIPT EXTENDER  //  DefiladeSE v%s",
		"ready": "Ready",
		"btn_reload_mods": "Reload Mods",
		"btn_dump_api": "Dump API",
		"btn_close": "Close [F9]",
		"tab_mods": "Mods & Settings",
		"tab_inspector": "Live Inspector",
		"tab_tools": "Modder Tools",
		"tab_console": "Console",
		"tab_logs": "Logs",
		"hdr_installed_mods": "Installed Mods (mods/ folder)",
		"btn_open_mods_dir": "Open mods/ Folder",
		"empty_mods": "No mods found yet.\nDrop mod folders containing mod.json + main.gd into:\n%s",
		"mod_meta": "ID: %s   |   Author: %s   |   Status: %s",
		"mod_error": "Error: %s",
		"chk_mod_enabled": "Mod Enabled",
		"lbl_mod_bp": "Battle Process:",
		"mod_bp_default_one": "Default (One Process)",
		"mod_bp_default_works": "Default (Two Processes — Mod Verified)",
		"mod_bp_works": "Two Processes (Compatible)",
		"mod_bp_one": "One Process (Safe)",
		"hdr_battle_process": "Solo Battle Process (SoloSplit)",
		"lbl_bp_mode": "Solo Battle Mode:",
		"bp_auto": "Auto (Recommended)",
		"bp_one": "Always One Process",
		"bp_two": "Always Two Processes",
		"bp_status_two": "Next solo battle: Two Processes (SoloSplit)  —  Smoother camera FPS in large battles (~18-21 GB RAM).",
		"bp_status_one_forced": "Next solo battle: One Process (forced by setting).",
		"bp_status_one_platform": "Next solo battle: One Process (platform default).",
		"bp_status_one_blocked": "Next solo battle: One Process (auto — incompatible/untested mods: %s).",
		"hdr_mcm": "Mod Configuration (%d settings)",
		"no_mcm": "This mod does not expose configurable MCM settings.",
		"ph_filter_nodes": "Filter nodes / scripts...",
		"btn_refresh": "Refresh",
		"btn_main": "Main",
		"insp_hint": "Select a node on the left (or click 'Main') to inspect live properties & methods.",
		"ph_filter_props": "Filter properties / methods (e.g. zoom, pitch, soldier, spawn)...",
		"hdr_methods": "Script Methods (double-click to send to Console)",
		"btn_set": "Set",
		"hdr_telemetry": "Live Engine & Battlefield Telemetry",
		"collecting_telemetry": "Collecting live telemetry...",
		"hdr_timescale": "Simulation Time Scale",
		"btn_pause": "Pause",
		"hdr_camera": "Live Tactical Camera Overrides (Main)",
		"lbl_cam_pitch": "Camera Pitch (deg):",
		"lbl_cam_zoom": "Camera Zoom Target:",
		"hdr_utilities": "Defilade Built-In Tuning Panels & Modder Utilities",
		"hdr_dock_overlay": "Mod Dock & Notification Overlay",
		"chk_show_dock": "Show Floating Mod Dock",
		"chk_auto_fade": "Auto-Fade When Idle",
		"chk_show_toasts": "Show Toast Notifications",
		"btn_reset_dock": "Reset Dock Position",
		"msg_dock_reset": "Mod Dock reset to default position (260, 12).",
		"btn_export_api": "Export Live Game API Dump (JSON)",
		"btn_open_dumps": "Open dumps/ Folder",
		"btn_reload_lang": "Reload Game Language",
		"msg_lang_reloaded": "Game language reloaded (%s).",
		"msg_lang_failed": "Game language table unavailable.",
		"msg_dumped_api": "Dumped API to: %s",
		"lbl_console_hint": "Variables in scope: game (Main), se (DefiladeSE), root, tree, selected (Inspector node), engine",
		"console_ready": "[color=#e8bc4a]DefiladeSE Live Console ready.[/color] Enter any GDScript expression below.\n",
		"ph_console_in": "e.g. game.set_cam_pitch(45.0)  or  game.soldiers.size()",
		"btn_eval": "Eval",
		"ph_filter_logs": "Filter logs...",
		"btn_copy_all": "Copy All",
		"dock_pill": "Mods (%d) %s",
		"dock_tooltip": "Click: Quick Mod Drawer  |  Right-Click / F9: Mod Menu  |  Drag: Move",
		"dock_header": "DefiladeSE v%s  //  Quick Dock",
		"dock_open_menu": "Mod Menu & Settings",
		"dock_hide": "Hide Dock",
		"toast_reloaded": "All mods reloaded.",
		"toast_dock_hidden": "Mod Dock hidden — press F9 anytime to open Mod Menu.",
		"state_match_short": "IN MATCH",
		"state_menu_short": "MENU",
		"state_match": "In Match",
		"state_menu": "Main Menu",
		"status_fmt": "%s  |  %d FPS  |  Time %.2fx",
		"stats_fmt": "State: %s   |   FPS: %d   |   Static Mem: %.1f MB\nSoldiers: %d   |   Squads: %d   |   Vehicles: %d\nScene Nodes: %d   |   Engine Objects: %d   |   Orphans: %d",
	},
	"zh": {
		"title": "DEFILADE 脚本扩展器  //  DefiladeSE v%s",
		"ready": "就绪",
		"btn_reload_mods": "重载模组",
		"btn_dump_api": "导出 API",
		"btn_close": "关闭 [F9]",
		"tab_mods": "模组与设置",
		"tab_inspector": "实时检查器",
		"tab_tools": "工具与沙盒",
		"tab_console": "控制台",
		"tab_logs": "日志",
		"hdr_installed_mods": "已安装模组 (mods/ 目录)",
		"btn_open_mods_dir": "打开 mods/ 文件夹",
		"empty_mods": "尚未发现任何模组。\n请将包含 mod.json + main.gd 的模组文件夹放入：\n%s",
		"mod_meta": "ID: %s   |   作者: %s   |   状态: %s",
		"mod_error": "错误: %s",
		"chk_mod_enabled": "启用此模组",
		"lbl_mod_bp": "战斗进程:",
		"mod_bp_default_one": "默认 (单进程)",
		"mod_bp_default_works": "默认 (双进程 — 模组已声明兼容)",
		"mod_bp_works": "双进程 (兼容)",
		"mod_bp_one": "单进程 (安全)",
		"hdr_battle_process": "单人战斗进程 (SoloSplit)",
		"lbl_bp_mode": "单人战斗模式:",
		"bp_auto": "自动 (推荐)",
		"bp_one": "始终单进程",
		"bp_two": "始终双进程",
		"bp_status_two": "下一场单人战斗: 双进程 (SoloSplit)  —  大规模战斗画面更流畅 (约需 18-21 GB 内存)。",
		"bp_status_one_forced": "下一场单人战斗: 单进程 (由当前设置指定)。",
		"bp_status_one_platform": "下一场单人战斗: 单进程 (平台默认)。",
		"bp_status_one_blocked": "下一场单人战斗: 单进程 (自动 — 未确认双进程兼容的模组: %s)。",
		"hdr_mcm": "模组配置 (%d 项设置)",
		"no_mcm": "该模组未提供可配置的 MCM 设置项。",
		"ph_filter_nodes": "筛选节点 / 脚本...",
		"btn_refresh": "刷新",
		"btn_main": "主场景",
		"insp_hint": "请在左侧选择一个节点（或点击“主场景”）以查看实时属性与方法。",
		"ph_filter_props": "筛选属性 / 方法 (例如 zoom, pitch, soldier, spawn)...",
		"hdr_methods": "脚本方法 (双击发送到控制台)",
		"btn_set": "应用",
		"hdr_telemetry": "引擎与战场实时遥测",
		"collecting_telemetry": "正在收集实时数据...",
		"hdr_timescale": "模拟时间流速",
		"btn_pause": "暂停",
		"hdr_camera": "战术镜头实时调节 (Main)",
		"lbl_cam_pitch": "镜头俯仰角 (度):",
		"lbl_cam_zoom": "镜头缩放目标:",
		"hdr_utilities": "内置调试面板与实用工具",
		"hdr_dock_overlay": "悬浮模组栏与通知浮层",
		"chk_show_dock": "显示悬浮模组栏",
		"chk_auto_fade": "空闲时自动淡出",
		"chk_show_toasts": "显示顶部通知提示",
		"btn_reset_dock": "重置悬浮栏位置",
		"msg_dock_reset": "悬浮模组栏已重置到默认位置 (260, 12)。",
		"btn_export_api": "导出实时游戏 API 快照 (JSON)",
		"btn_open_dumps": "打开 dumps/ 文件夹",
		"btn_reload_lang": "重载游戏语言",
		"msg_lang_reloaded": "已重新加载游戏语言 (%s)。",
		"msg_lang_failed": "无法访问游戏语言表。",
		"msg_dumped_api": "API 已导出至: %s",
		"lbl_console_hint": "可用变量: game (Main), se (DefiladeSE), root, tree, selected (当前选中节点), engine",
		"console_ready": "[color=#e8bc4a]DefiladeSE 实时控制台已就绪。[/color] 请在下方输入任意 GDScript 表达式。\n",
		"ph_console_in": "例如 game.set_cam_pitch(45.0) 或 game.soldiers.size()",
		"btn_eval": "执行",
		"ph_filter_logs": "筛选日志...",
		"btn_copy_all": "复制全部",
		"dock_pill": "模组 (%d) %s",
		"dock_tooltip": "左键: 快捷模组抽屉  |  右键 / F9: 模组菜单  |  拖动: 移动位置",
		"dock_header": "DefiladeSE v%s  //  快捷栏",
		"dock_open_menu": "模组菜单与设置",
		"dock_hide": "隐藏悬浮栏",
		"toast_reloaded": "所有模组已重新加载。",
		"toast_dock_hidden": "悬浮模组栏已隐藏 — 随时按 F9 打开模组菜单。",
		"state_match_short": "战斗中",
		"state_menu_short": "主菜单",
		"state_match": "战斗中",
		"state_menu": "主菜单",
		"status_fmt": "%s  |  %d FPS  |  速度 %.2fx",
		"stats_fmt": "状态: %s   |   FPS: %d   |   静态内存: %.1f MB\n士兵: %d   |   小队: %d   |   载具: %d\n场景节点: %d   |   引擎对象: %d   |   孤立节点: %d",
	},
	"ko": {
		"title": "DEFILADE 스크립트 확장기  //  DefiladeSE v%s",
		"ready": "준비됨",
		"btn_reload_mods": "모드 다시 불러오기",
		"btn_dump_api": "API 덤프",
		"btn_close": "닫기 [F9]",
		"tab_mods": "모드 및 설정",
		"tab_inspector": "실시간 검사기",
		"tab_tools": "모더 도구",
		"tab_console": "콘솔",
		"tab_logs": "로그",
		"hdr_installed_mods": "설치된 모드 (mods/ 폴더)",
		"btn_open_mods_dir": "mods/ 폴더 열기",
		"empty_mods": "설치된 모드가 없습니다.\nmod.json + main.gd 가 포함된 모드 폴더를 다음 경로에 넣으세요:\n%s",
		"mod_meta": "ID: %s   |   제작자: %s   |   상태: %s",
		"mod_error": "오류: %s",
		"chk_mod_enabled": "모드 활성화",
		"lbl_mod_bp": "전투 프로세스:",
		"mod_bp_default_one": "기본값 (단일 프로세스)",
		"mod_bp_default_works": "기본값 (이중 프로세스 — 모드 호환 선언)",
		"mod_bp_works": "이중 프로세스 (호환)",
		"mod_bp_one": "단일 프로세스 (안전)",
		"hdr_battle_process": "솔로 전투 프로세스 (SoloSplit)",
		"lbl_bp_mode": "솔로 전투 모드:",
		"bp_auto": "자동 (권장)",
		"bp_one": "항상 단일 프로세스",
		"bp_two": "항상 이중 프로세스",
		"bp_status_two": "다음 솔로 전투: 이중 프로세스 (SoloSplit)  —  대규모 전투 시 카메라 FPS 향상 (약 18-21 GB RAM).",
		"bp_status_one_forced": "다음 솔로 전투: 단일 프로세스 (설정으로 고정됨).",
		"bp_status_one_platform": "다음 솔로 전투: 단일 프로세스 (플랫폼 기본값).",
		"bp_status_one_blocked": "다음 솔로 전투: 단일 프로세스 (자동 — 미검증 모드: %s).",
		"hdr_mcm": "모드 설정 (%d개 항목)",
		"no_mcm": "이 모드는 설정 가능한 MCM 옵션을 제공하지 않습니다.",
		"ph_filter_nodes": "노드 / 스크립트 검색...",
		"btn_refresh": "새로고침",
		"btn_main": "Main",
		"insp_hint": "왼쪽에서 노드를 선택하거나 'Main'을 클릭해 실시간 속성 및 메서드를 확인하세요.",
		"ph_filter_props": "속성 / 메서드 검색 (예: zoom, pitch, soldier, spawn)...",
		"hdr_methods": "스크립트 메서드 (더블클릭 시 콘솔로 전송)",
		"btn_set": "적용",
		"hdr_telemetry": "실시간 엔진 및 전장 상태",
		"collecting_telemetry": "실시간 데이터 수집 중...",
		"hdr_timescale": "시뮬레이션 배속",
		"btn_pause": "일시정지",
		"hdr_camera": "실시간 전술 카메라 조정 (Main)",
		"lbl_cam_pitch": "카메라 각도 (도):",
		"lbl_cam_zoom": "카메라 줌 목표:",
		"hdr_utilities": "내장 튜닝 패널 및 모더 유틸리티",
		"hdr_dock_overlay": "모드 독 및 알림 오버레이",
		"chk_show_dock": "플로팅 모드 독 표시",
		"chk_auto_fade": "대기 시 자동 투명화",
		"chk_show_toasts": "상단 알림 토스트 표시",
		"btn_reset_dock": "독 위치 초기화",
		"msg_dock_reset": "모드 독 위치가 기본값 (260, 12)으로 초기화되었습니다.",
		"btn_export_api": "실시간 게임 API 덤프 저장 (JSON)",
		"btn_open_dumps": "dumps/ 폴더 열기",
		"btn_reload_lang": "게임 언어 다시 적용",
		"msg_lang_reloaded": "게임 언어 테이블을 다시 적용했습니다 (%s).",
		"msg_lang_failed": "게임 언어 테이블을 찾을 수 없습니다.",
		"msg_dumped_api": "API 저장 위치: %s",
		"lbl_console_hint": "사용 가능 변수: game (Main), se (DefiladeSE), root, tree, selected (선택 노드), engine",
		"console_ready": "[color=#e8bc4a]DefiladeSE 실시간 콘솔 준비 완료.[/color] 아래에 GDScript 식을 입력하세요.\n",
		"ph_console_in": "예: game.set_cam_pitch(45.0) 또는 game.soldiers.size()",
		"btn_eval": "실행",
		"ph_filter_logs": "로그 필터...",
		"btn_copy_all": "전체 복사",
		"dock_pill": "모드 (%d) %s",
		"dock_tooltip": "좌클릭: 빠른 모드 서랍  |  우클릭 / F9: 모드 메뉴  |  드래그: 이동",
		"dock_header": "DefiladeSE v%s  //  빠른 독",
		"dock_open_menu": "모드 메뉴 및 설정",
		"dock_hide": "독 숨기기",
		"toast_reloaded": "모든 모드를 다시 불러왔습니다.",
		"toast_dock_hidden": "모드 독이 숨겨졌습니다 — 언제든 F9 키로 모드 메뉴를 열 수 있습니다.",
		"state_match_short": "전투 중",
		"state_menu_short": "메뉴",
		"state_match": "전투 중",
		"state_menu": "메인 메뉴",
		"status_fmt": "%s  |  %d FPS  |  배속 %.2fx",
		"stats_fmt": "상태: %s   |   FPS: %d   |   정적 메모리: %.1f MB\n병사: %d   |   분대: %d   |   차량: %d\n씬 노드: %d   |   엔진 오브젝트: %d   |   고아 노드: %d",
	},
	"tr": {
		"title": "DEFILADE SCRIPT EXTENDER  //  DefiladeSE v%s",
		"ready": "Hazır",
		"btn_reload_mods": "Modları Yenile",
		"btn_dump_api": "API Dışa Aktar",
		"btn_close": "Kapat [F9]",
		"tab_mods": "Modlar ve Ayarlar",
		"tab_inspector": "Canlı İnceleyici",
		"tab_tools": "Mod Araçları",
		"tab_console": "Konsol",
		"tab_logs": "Kayıtlar",
		"hdr_installed_mods": "Yüklü Modlar (mods/ klasörü)",
		"btn_open_mods_dir": "mods/ Klasörünü Aç",
		"empty_mods": "Henüz mod bulunamadı.\nmod.json + main.gd içeren mod klasörlerini buraya bırakın:\n%s",
		"mod_meta": "ID: %s   |   Yapımcı: %s   |   Durum: %s",
		"mod_error": "Hata: %s",
		"chk_mod_enabled": "Mod Etkin",
		"lbl_mod_bp": "Savaş Süreci:",
		"mod_bp_default_one": "Varsayılan (Tek Süreç)",
		"mod_bp_default_works": "Varsayılan (Çift Süreç — Mod Uyumlu)",
		"mod_bp_works": "Çift Süreç (Uyumlu)",
		"mod_bp_one": "Tek Süreç (Güvenli)",
		"hdr_battle_process": "Solo Savaş Süreci (SoloSplit)",
		"lbl_bp_mode": "Solo Savaş Modu:",
		"bp_auto": "Otomatik (Önerilen)",
		"bp_one": "Her Zaman Tek Süreç",
		"bp_two": "Her Zaman Çift Süreç",
		"bp_status_two": "Sonraki solo savaş: Çift Süreç (SoloSplit)  —  Büyük savaşlarda daha akıcı kamera FPS (~18-21 GB RAM).",
		"bp_status_one_forced": "Sonraki solo savaş: Tek Süreç (ayar tarafından zorlandı).",
		"bp_status_one_platform": "Sonraki solo savaş: Tek Süreç (platform varsayılanı).",
		"bp_status_one_blocked": "Sonraki solo savaş: Tek Süreç (otomatik — uyumsuz/test edilmemiş modlar: %s).",
		"hdr_mcm": "Mod Yapılandırması (%d ayar)",
		"no_mcm": "Bu mod yapılandırılabilir MCM ayarı sunmuyor.",
		"ph_filter_nodes": "Düğüm / betik filtrele...",
		"btn_refresh": "Yenile",
		"btn_main": "Main",
		"insp_hint": "Canlı özellikleri ve metotları görmek için soldan bir düğüm seçin (veya 'Main' tıklayın).",
		"ph_filter_props": "Özellik / metot filtrele (örn. zoom, pitch, soldier, spawn)...",
		"hdr_methods": "Betik Metotları (Konsola göndermek için çift tıklayın)",
		"btn_set": "Uygula",
		"hdr_telemetry": "Canlı Motor ve Savaş Alanı Telemetrisi",
		"collecting_telemetry": "Canlı veriler toplanıyor...",
		"hdr_timescale": "Simülasyon Zaman Hızı",
		"btn_pause": "Duraklat",
		"hdr_camera": "Canlı Taktik Kamera Ayarları (Main)",
		"lbl_cam_pitch": "Kamera Eğimi (derece):",
		"lbl_cam_zoom": "Kamera Yakınlaştırma:",
		"hdr_utilities": "Defilade Yerleşik Panelleri ve Araçlar",
		"hdr_dock_overlay": "Mod Çubuğu ve Bildirim Katmanı",
		"chk_show_dock": "Kayan Mod Çubuğunu Göster",
		"chk_auto_fade": "Boştayken Soluklaştır",
		"chk_show_toasts": "Bildirim Balonlarını Göster",
		"btn_reset_dock": "Konumu Sıfırla",
		"msg_dock_reset": "Mod Çubuğu varsayılan konuma sıfırlandı (260, 12).",
		"btn_export_api": "Canlı Oyun API Dökümünü Kaydet (JSON)",
		"btn_open_dumps": "dumps/ Klasörünü Aç",
		"btn_reload_lang": "Oyun Dilini Yeniden Yükle",
		"msg_lang_reloaded": "Oyun dili yeniden yüklendi (%s).",
		"msg_lang_failed": "Oyun dil tablosuna ulaşılamadı.",
		"msg_dumped_api": "API kaydedildi: %s",
		"lbl_console_hint": "Değişkenler: game (Main), se (DefiladeSE), root, tree, selected (Seçili düğüm), engine",
		"console_ready": "[color=#e8bc4a]DefiladeSE Canlı Konsol hazır.[/color] Aşağıya herhangi bir GDScript ifadesi yazın.\n",
		"ph_console_in": "örn. game.set_cam_pitch(45.0)  veya  game.soldiers.size()",
		"btn_eval": "Çalıştır",
		"ph_filter_logs": "Kayıtları filtrele...",
		"btn_copy_all": "Tümünü Kopyala",
		"dock_pill": "Modlar (%d) %s",
		"dock_tooltip": "Tık: Hızlı Mod Menüsü  |  Sağ Tık / F9: Mod Menüsü  |  Sürükle: Taşı",
		"dock_header": "DefiladeSE v%s  //  Hızlı Çubuk",
		"dock_open_menu": "Mod Menüsü ve Ayarlar",
		"dock_hide": "Çubuğu Gizle",
		"toast_reloaded": "Tüm modlar yeniden yüklendi.",
		"toast_dock_hidden": "Mod Çubuğu gizlendi — Mod Menüsünü açmak için istediğiniz zaman F9'a basın.",
		"state_match_short": "MAÇTA",
		"state_menu_short": "MENÜ",
		"state_match": "Maçta",
		"state_menu": "Ana Menü",
		"status_fmt": "%s  |  %d FPS  |  Hız %.2fx",
		"stats_fmt": "Durum: %s   |   FPS: %d   |   Statik Bellek: %.1f MB\nAskerler: %d   |   Mangalar: %d   |   Araçlar: %d\nSahne Düğümleri: %d   |   Motor Nesneleri: %d   |   Sahipsiz: %d",
	},
}

var _se: Node = null
var _is_open: bool = false
var _ui_font: SystemFont = null
var _updating_lang_ui: bool = false

# UI Root & Theme
var _root_ctrl: Control = null
var _backdrop: ColorRect = null
var _window: PanelContainer = null
var _title_lbl: Label = null
var _status_lbl: Label = null
var _ui_lang_opt: OptionButton = null
var _reload_btn: Button = null
var _dump_btn: Button = null
var _close_btn: Button = null
var _tabs: TabContainer = null

# Centralized Collapsible, Draggable Mod Dock
var _dock_root: Control = null
var _dock_btn: Button = null
var _dock_popup: PanelContainer = null
var _dock_list_box: VBoxContainer = null
var _dock_open: bool = false
var _dock_hover: bool = false
var _dock_mouse_down: bool = false
var _dock_dragging: bool = false
var _dock_press_pos: Vector2 = Vector2.ZERO
var _dock_orig_pos: Vector2 = Vector2.ZERO
var _dock_vis_chk: CheckBox = null

# Centralized Top-Center Toast Notification Stack
var _toast_box: VBoxContainer = null
var _toasts: Array = [] # Array[{ panel, time_left, fade_time }]
const MAX_TOASTS := 4

# Tab 1: Mods & MCM
var _mods_left_hdr: Label = null
var _open_dir_btn: Button = null
var _mod_list: ItemList = null
var _mod_details_box: VBoxContainer = null
var _selected_mod_id: String = ""

# Tab 2: Live Inspector
var _tree_search: LineEdit = null
var _ref_btn: Button = null
var _main_btn: Button = null
var _scene_tree: Tree = null
var _prop_search: LineEdit = null
var _inspector_header: Label = null
var _props_box: VBoxContainer = null
var _meth_lbl: Label = null
var _methods_list: ItemList = null
var _selected_node: Node = null
var _tree_item_to_node: Dictionary = {}

# Tab 3: Tools & Sandbox
var _tel_hdr: Label = null
var _stats_label: Label = null
var _ts_hdr: Label = null
var _pause_btn: Button = null
var _timescale_slider: HSlider = null
var _timescale_val_lbl: Label = null
var _cam_hdr: Label = null
var _pitch_lbl: Label = null
var _pitch_slider: HSlider = null
var _pitch_val_lbl: Label = null
var _zoom_lbl: Label = null
var _zoom_slider: HSlider = null
var _zoom_val_lbl: Label = null
var _util_hdr: Label = null
var _bp_hdr: Label = null
var _bp_mode_lbl: Label = null
var _bp_mode_opt: OptionButton = null
var _bp_status_lbl: Label = null
var _updating_bp_ui: bool = false
var _dock_hdr: Label = null
var _fade_chk: CheckBox = null
var _toast_chk: CheckBox = null
var _reset_dock_btn: Button = null
var _dump_full_btn: Button = null
var _open_dumps_btn: Button = null
var _reload_lang_btn: Button = null
var _tools_status_lbl: Label = null

# Tab 4: Console
var _console_hint_lbl: Label = null
var _console_out: RichTextLabel = null
var _console_in: LineEdit = null
var _console_run_btn: Button = null
var _console_history: Array = []
var _history_idx: int = -1

# Tab 5: Logs
var _log_filter: LineEdit = null
var _log_level_opt: OptionButton = null
var _log_copy_btn: Button = null
var _log_view: RichTextLabel = null

var _stats_timer: float = 0.0

func _lang_code() -> String:
	if _se != null and _se.has_method("get_effective_ui_language"):
		var lc: String = str(_se.call("get_effective_ui_language"))
		if _I18N.has(lc):
			return lc
	return "en"

func _t(key: String) -> String:
	var lc: String = _lang_code()
	var tbl: Dictionary = _I18N.get(lc, _I18N["en"]) as Dictionary
	if tbl.has(key):
		return str(tbl[key])
	var en_tbl: Dictionary = _I18N["en"] as Dictionary
	return str(en_tbl.get(key, key))

func _update_font_order() -> void:
	if _ui_font == null:
		return
	var lc: String = _lang_code()
	if lc == "ko":
		_ui_font.font_names = PackedStringArray([
			"Malgun Gothic", "Apple SD Gothic Neo", "Noto Sans CJK KR",
			"Microsoft YaHei UI", "PingFang SC", "Noto Sans CJK SC",
			"Segoe UI", "Arial",
		])
	elif lc == "zh":
		_ui_font.font_names = PackedStringArray([
			"Microsoft YaHei UI", "PingFang SC", "Noto Sans CJK SC",
			"Malgun Gothic", "Apple SD Gothic Neo", "Noto Sans CJK KR",
			"Segoe UI", "Arial",
		])
	else:
		_ui_font.font_names = PackedStringArray([
			"Segoe UI", "Microsoft YaHei UI", "Malgun Gothic",
			"PingFang SC", "Apple SD Gothic Neo", "Noto Sans CJK SC",
			"Noto Sans CJK KR", "Arial",
		])

func apply_language() -> void:
	_update_font_order()
	if _title_lbl != null:
		_title_lbl.text = _t("title") % str(_se.get("SE_VERSION"))
	if _reload_btn != null:
		_reload_btn.text = _t("btn_reload_mods")
	if _dump_btn != null:
		_dump_btn.text = _t("btn_dump_api")
	if _close_btn != null:
		_close_btn.text = _t("btn_close")
	if _tabs != null and _tabs.get_tab_count() >= 5:
		_tabs.set_tab_title(0, _t("tab_mods"))
		_tabs.set_tab_title(1, _t("tab_inspector"))
		_tabs.set_tab_title(2, _t("tab_tools"))
		_tabs.set_tab_title(3, _t("tab_console"))
		_tabs.set_tab_title(4, _t("tab_logs"))
	if _mods_left_hdr != null:
		_mods_left_hdr.text = _t("hdr_installed_mods")
	if _open_dir_btn != null:
		_open_dir_btn.text = _t("btn_open_mods_dir")
	if _tree_search != null:
		_tree_search.placeholder_text = _t("ph_filter_nodes")
	if _ref_btn != null:
		_ref_btn.text = _t("btn_refresh")
	if _main_btn != null:
		_main_btn.text = _t("btn_main")
	if _inspector_header != null and _selected_node == null:
		_inspector_header.text = _t("insp_hint")
	if _prop_search != null:
		_prop_search.placeholder_text = _t("ph_filter_props")
	if _meth_lbl != null:
		_meth_lbl.text = _t("hdr_methods")
	if _tel_hdr != null:
		_tel_hdr.text = _t("hdr_telemetry")
	if _ts_hdr != null:
		_ts_hdr.text = _t("hdr_timescale")
	if _pause_btn != null:
		_pause_btn.text = _t("btn_pause")
	if _cam_hdr != null:
		_cam_hdr.text = _t("hdr_camera")
	if _pitch_lbl != null:
		_pitch_lbl.text = _t("lbl_cam_pitch")
	if _zoom_lbl != null:
		_zoom_lbl.text = _t("lbl_cam_zoom")
	if _util_hdr != null:
		_util_hdr.text = _t("hdr_utilities")
	if _bp_hdr != null:
		_bp_hdr.text = _t("hdr_battle_process")
	if _bp_mode_lbl != null:
		_bp_mode_lbl.text = _t("lbl_bp_mode")
	_refresh_battle_process_ui()
	if _dock_hdr != null:
		_dock_hdr.text = _t("hdr_dock_overlay")
	if _dock_vis_chk != null:
		_dock_vis_chk.text = _t("chk_show_dock")
	if _fade_chk != null:
		_fade_chk.text = _t("chk_auto_fade")
	if _toast_chk != null:
		_toast_chk.text = _t("chk_show_toasts")
	if _reset_dock_btn != null:
		_reset_dock_btn.text = _t("btn_reset_dock")
	if _dump_full_btn != null:
		_dump_full_btn.text = _t("btn_export_api")
	if _open_dumps_btn != null:
		_open_dumps_btn.text = _t("btn_open_dumps")
	if _reload_lang_btn != null:
		_reload_lang_btn.text = _t("btn_reload_lang")
	if _console_hint_lbl != null:
		_console_hint_lbl.text = _t("lbl_console_hint")
	if _console_in != null:
		_console_in.placeholder_text = _t("ph_console_in")
	if _console_run_btn != null:
		_console_run_btn.text = _t("btn_eval")
	if _log_filter != null:
		_log_filter.placeholder_text = _t("ph_filter_logs")
	if _log_copy_btn != null:
		_log_copy_btn.text = _t("btn_copy_all")
	if _dock_btn != null:
		_dock_btn.tooltip_text = _t("dock_tooltip")
	if _ui_lang_opt != null and _se != null:
		var cfg: Dictionary = _se.get("config") as Dictionary
		var pref: String = str(cfg.get("ui_language", "auto")).to_lower()
		var idx: int = _LANG_CODES.find(pref)
		if idx < 0:
			idx = 0
		_updating_lang_ui = true
		_ui_lang_opt.select(idx)
		_updating_lang_ui = false
	_refresh_dock()
	_refresh_mod_list()
	_update_status_and_stats()

func setup(se_node: Node) -> void:
	_se = se_node
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_se.connect("log_added", _on_log_added)
	_se.connect("mods_changed", refresh_all)
	if _se.has_signal("dock_changed"):
		_se.connect("dock_changed", _refresh_dock)
	if _se.has_signal("toast_requested"):
		_se.connect("toast_requested", _on_toast_requested)
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_resized):
		vp.size_changed.connect(_on_viewport_resized)
	apply_language()
	refresh_all()

func _input(event: InputEvent) -> void:
	if not _dock_open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_set_dock_open(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed:
		var mp: Vector2 = event.position
		var in_btn: bool = (_dock_btn != null and _dock_btn.get_global_rect().has_point(mp))
		var in_pop: bool = (_dock_popup != null and _dock_popup.visible and _dock_popup.get_global_rect().has_point(mp))
		if not in_btn and not in_pop:
			_set_dock_open(false)

func _process(delta: float) -> void:
	if _se == null:
		return
	_tick_dock_alpha(delta)
	_tick_toasts(delta)
	_stats_timer += delta
	if _stats_timer >= 0.4:
		_stats_timer = 0.0
		_update_status_and_stats()

func toggle_menu() -> void:
	set_menu_open(not _is_open)

func set_menu_open(open: bool) -> void:
	_is_open = open
	if open:
		_set_dock_open(false)
	if _backdrop:
		_backdrop.visible = open
	if _window:
		_window.visible = open
	if open:
		refresh_all()
		_rebuild_scene_tree()

func refresh_all() -> void:
	_refresh_dock()
	_refresh_mod_list()
	_refresh_battle_process_ui()
	_refresh_logs()

# ---------------------------------------------------------------------------
# Theme Construction (Dark Tactical Slate + Warm Military Amber)
# ---------------------------------------------------------------------------

func _create_tactical_theme() -> Theme:
	var t := Theme.new()

	_ui_font = SystemFont.new()
	_update_font_order()
	t.default_font = _ui_font

	var bg_panel := StyleBoxFlat.new()
	bg_panel.bg_color = Color(0.085, 0.095, 0.105, 0.96)
	bg_panel.border_color = Color(0.28, 0.33, 0.36, 0.95)
	bg_panel.set_border_width_all(1)
	bg_panel.set_corner_radius_all(5)
	bg_panel.set_content_margin_all(10)
	t.set_stylebox("panel", "PanelContainer", bg_panel)

	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = Color(0.15, 0.175, 0.195, 1.0)
	btn_normal.border_color = Color(0.30, 0.35, 0.38, 1.0)
	btn_normal.set_border_width_all(1)
	btn_normal.set_corner_radius_all(3)
	btn_normal.set_content_margin_all(6)

	var btn_hover: StyleBoxFlat = btn_normal.duplicate()
	btn_hover.bg_color = Color(0.21, 0.25, 0.28, 1.0)
	btn_hover.border_color = Color(0.86, 0.66, 0.24, 1.0)

	var btn_pressed: StyleBoxFlat = btn_normal.duplicate()
	btn_pressed.bg_color = Color(0.75, 0.54, 0.16, 0.35)
	btn_pressed.border_color = Color(0.95, 0.74, 0.28, 1.0)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_color("font_color", "Button", Color(0.92, 0.94, 0.96))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.92, 0.72))

	var input_bg := StyleBoxFlat.new()
	input_bg.bg_color = Color(0.055, 0.065, 0.075, 1.0)
	input_bg.border_color = Color(0.26, 0.31, 0.35, 1.0)
	input_bg.set_border_width_all(1)
	input_bg.set_corner_radius_all(3)
	input_bg.set_content_margin_all(5)
	t.set_stylebox("normal", "LineEdit", input_bg)
	t.set_stylebox("panel", "ItemList", input_bg)
	t.set_stylebox("panel", "Tree", input_bg)
	t.set_stylebox("normal", "RichTextLabel", input_bg)

	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color(0.105, 0.118, 0.132, 1.0)
	tab_panel.border_color = Color(0.25, 0.30, 0.34, 1.0)
	tab_panel.set_border_width_all(1)
	tab_panel.set_content_margin_all(10)
	t.set_stylebox("panel", "TabContainer", tab_panel)

	var tab_sel := StyleBoxFlat.new()
	tab_sel.bg_color = Color(0.18, 0.21, 0.24, 1.0)
	tab_sel.border_color = Color(0.90, 0.68, 0.22, 1.0)
	tab_sel.border_width_top = 2
	tab_sel.border_width_left = 1
	tab_sel.border_width_right = 1
	tab_sel.set_content_margin_all(7)
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)

	var tab_unsel := StyleBoxFlat.new()
	tab_unsel.bg_color = Color(0.10, 0.115, 0.13, 1.0)
	tab_unsel.border_color = Color(0.22, 0.26, 0.30, 1.0)
	tab_unsel.set_border_width_all(1)
	tab_unsel.set_content_margin_all(7)
	t.set_stylebox("tab_unselected", "TabContainer", tab_unsel)

	t.set_color("font_color", "Label", Color(0.89, 0.91, 0.94))
	t.set_font_size("font_size", "Label", 13)
	t.set_font_size("font_size", "Button", 13)
	t.set_font_size("font_size", "LineEdit", 13)
	t.set_font_size("font_size", "Tree", 13)
	t.set_font_size("font_size", "ItemList", 13)
	return t

# ---------------------------------------------------------------------------
# UI Hierarchy
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "ModMenuRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.theme = _create_tactical_theme()
	add_child(_root_ctrl)

	# Compact, draggable, auto-fading Mod Dock (single pill + collapsible drawer)
	_build_mod_dock()

	# Centralized top-center Toast Notification Stack (click-through, max 4)
	_build_toast_stack()

	# Dimmed click-catching backdrop (only visible when menu is open)
	_backdrop = ColorRect.new()
	_backdrop.name = "Backdrop"
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.02, 0.03, 0.04, 0.58)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.visible = false
	_root_ctrl.add_child(_backdrop)

	# Centered main window (84% width x 82% height)
	_window = PanelContainer.new()
	_window.name = "MainWindow"
	_window.anchor_left = 0.08
	_window.anchor_top = 0.09
	_window.anchor_right = 0.92
	_window.anchor_bottom = 0.91
	_window.offset_left = 0
	_window.offset_top = 0
	_window.offset_right = 0
	_window.offset_bottom = 0
	_window.mouse_filter = Control.MOUSE_FILTER_STOP
	_window.visible = false
	_root_ctrl.add_child(_window)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	_window.add_child(main_vbox)

	# --- Header bar ---
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	main_vbox.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.text = _t("title") % str(_se.get("SE_VERSION"))
	_title_lbl.add_theme_color_override("font_color", Color(0.95, 0.75, 0.28))
	_title_lbl.add_theme_font_size_override("font_size", 16)
	header.add_child(_title_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_status_lbl = Label.new()
	_status_lbl.text = _t("ready")
	_status_lbl.add_theme_color_override("font_color", Color(0.68, 0.78, 0.85))
	header.add_child(_status_lbl)

	_ui_lang_opt = OptionButton.new()
	_ui_lang_opt.focus_mode = Control.FOCUS_NONE
	for lbl_v in _LANG_LABELS:
		_ui_lang_opt.add_item(str(lbl_v))
	_ui_lang_opt.item_selected.connect(func(idx: int):
		if _updating_lang_ui:
			return
		if idx >= 0 and idx < _LANG_CODES.size() and _se != null and _se.has_method("set_ui_language"):
			_se.call("set_ui_language", str(_LANG_CODES[idx]))
	)
	header.add_child(_ui_lang_opt)

	_reload_btn = Button.new()
	_reload_btn.text = _t("btn_reload_mods")
	_reload_btn.pressed.connect(func(): _se.call("reload_all_mods"))
	header.add_child(_reload_btn)

	_dump_btn = Button.new()
	_dump_btn.text = _t("btn_dump_api")
	_dump_btn.pressed.connect(func():
		var p: String = _se.call("dump_game_api", "defilade_api_dump.json")
		if _tools_status_lbl:
			_tools_status_lbl.text = _t("msg_dumped_api") % p
	)
	header.add_child(_dump_btn)

	_close_btn = Button.new()
	_close_btn.text = _t("btn_close")
	_close_btn.pressed.connect(func(): set_menu_open(false))
	header.add_child(_close_btn)

	# --- TabContainer ---
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(_tabs)

	_tabs.add_child(_build_mods_tab())
	_tabs.add_child(_build_inspector_tab())
	_tabs.add_child(_build_tools_tab())
	_tabs.add_child(_build_console_tab())
	_tabs.add_child(_build_logs_tab())

# ---------------------------------------------------------------------------
# Tab 1: Mods & MCM Settings
# ---------------------------------------------------------------------------

func _build_mods_tab() -> Control:
	var split := HSplitContainer.new()
	split.name = "Mods & Settings"
	split.split_offset = 310

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(280, 0)
	left.add_theme_constant_override("separation", 6)
	split.add_child(left)

	_mods_left_hdr = Label.new()
	_mods_left_hdr.text = _t("hdr_installed_mods")
	_mods_left_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	left.add_child(_mods_left_hdr)

	_mod_list = ItemList.new()
	_mod_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mod_list.item_selected.connect(_on_mod_selected)
	left.add_child(_mod_list)

	var left_btns := HBoxContainer.new()
	left.add_child(left_btns)

	_open_dir_btn = Button.new()
	_open_dir_btn.text = _t("btn_open_mods_dir")
	_open_dir_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_open_dir_btn.pressed.connect(func():
		var dirs: Array = _se.get("mod_search_dirs")
		if dirs.size() > 0:
			OS.shell_open(dirs[0])
	)
	left_btns.add_child(_open_dir_btn)

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_scroll)

	var right_margin := MarginContainer.new()
	right_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_margin.add_theme_constant_override("margin_left", 10)
	right_margin.add_theme_constant_override("margin_right", 10)
	right_margin.add_theme_constant_override("margin_top", 4)
	right_scroll.add_child(right_margin)

	_mod_details_box = VBoxContainer.new()
	_mod_details_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mod_details_box.add_theme_constant_override("separation", 8)
	right_margin.add_child(_mod_details_box)

	return split

func _refresh_mod_list() -> void:
	if _mod_list == null:
		return
	_mod_list.clear()
	var order: Array = _se.get("mod_order")
	var mods_dict: Dictionary = _se.get("mods")
	var sel_idx := -1

	for i in range(order.size()):
		var mid: String = order[i]
		var rec: Dictionary = mods_dict[mid]
		var st: String = rec["status"]
		var tag := "[ON]" if st == "loaded" else ("[OFF]" if st == "disabled" else "[ERR]")
		var label := "%s %s v%s" % [tag, rec["manifest"]["name"], rec["manifest"]["version"]]
		_mod_list.add_item(label)
		_mod_list.set_item_metadata(i, mid)
		if st == "loaded":
			_mod_list.set_item_custom_fg_color(i, Color(0.55, 0.92, 0.62))
		elif st == "error":
			_mod_list.set_item_custom_fg_color(i, Color(0.98, 0.45, 0.45))
		else:
			_mod_list.set_item_custom_fg_color(i, Color(0.58, 0.62, 0.66))
		if mid == _selected_mod_id:
			sel_idx = i

	if order.size() > 0:
		if sel_idx < 0:
			sel_idx = 0
		_mod_list.select(sel_idx)
		_on_mod_selected(sel_idx)
	else:
		_render_empty_mods_info()

func _render_empty_mods_info() -> void:
	for c in _mod_details_box.get_children():
		c.queue_free()
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.text = _t("empty_mods") % str(_se.get("mod_search_dirs")[0])
	_mod_details_box.add_child(lbl)

func _on_mod_selected(idx: int) -> void:
	if idx < 0 or idx >= _mod_list.item_count:
		return
	_selected_mod_id = str(_mod_list.get_item_metadata(idx))
	_render_mod_details(_selected_mod_id)

func _render_mod_details(mid: String) -> void:
	for c in _mod_details_box.get_children():
		c.queue_free()
	var mods_dict: Dictionary = _se.get("mods")
	if not mods_dict.has(mid):
		return
	var rec: Dictionary = mods_dict[mid]
	var m: Dictionary = rec["manifest"]

	var title := Label.new()
	title.text = "%s  (v%s)" % [m["name"], m["version"]]
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.96, 0.78, 0.30))
	_mod_details_box.add_child(title)

	var meta := Label.new()
	meta.text = _t("mod_meta") % [mid, m["author"], rec["status"].to_upper()]
	meta.add_theme_color_override("font_color", Color(0.68, 0.74, 0.80))
	_mod_details_box.add_child(meta)

	if str(m.get("description", "")) != "":
		var desc := Label.new()
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		desc.text = str(m["description"])
		_mod_details_box.add_child(desc)

	if str(rec.get("error", "")) != "":
		var err_lbl := Label.new()
		err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		err_lbl.add_theme_color_override("font_color", Color(1.0, 0.42, 0.42))
		err_lbl.text = _t("mod_error") % str(rec["error"])
		_mod_details_box.add_child(err_lbl)

	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 14)
	_mod_details_box.add_child(ctrl_row)

	var enable_chk := CheckBox.new()
	enable_chk.text = _t("chk_mod_enabled")
	enable_chk.button_pressed = (rec["status"] != "disabled")
	enable_chk.toggled.connect(func(on: bool): _se.call("set_mod_enabled", mid, on))
	ctrl_row.add_child(enable_chk)

	var bp_lbl := Label.new()
	bp_lbl.text = _t("lbl_mod_bp")
	bp_lbl.add_theme_color_override("font_color", Color(0.75, 0.80, 0.86))
	ctrl_row.add_child(bp_lbl)

	var bp_opt := OptionButton.new()
	var default_bp: String = str(_se.call("get_mod_default_battle_mode", mid)) if _se.has_method("get_mod_default_battle_mode") else str(m.get("battle_process", "")).strip_edges().to_lower()
	bp_opt.add_item(_t("mod_bp_default_works") if default_bp == "works" else _t("mod_bp_default_one"))
	bp_opt.add_item(_t("mod_bp_works"))
	bp_opt.add_item(_t("mod_bp_one"))
	var cur_ov: String = str(_se.call("get_mod_battle_process_override", mid)) if _se.has_method("get_mod_battle_process_override") else ""
	var ov_idx: int = _MOD_BP_MODES.find(cur_ov)
	bp_opt.select(ov_idx if ov_idx >= 0 else 0)
	bp_opt.item_selected.connect(func(idx: int):
		if _se != null and idx >= 0 and idx < _MOD_BP_MODES.size() and _se.has_method("set_mod_battle_process_override"):
			_se.call("set_mod_battle_process_override", mid, str(_MOD_BP_MODES[idx]))
			_refresh_battle_process_ui()
	)
	ctrl_row.add_child(bp_opt)

	var sep := HSeparator.new()
	_mod_details_box.add_child(sep)

	# --- MCM Settings Section ---
	var all_settings: Dictionary = _se.get("registered_settings")
	var list: Array = all_settings.get(mid, [])
	var hdr := Label.new()
	hdr.text = _t("hdr_mcm") % list.size()
	hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	_mod_details_box.add_child(hdr)

	if list.is_empty():
		var none := Label.new()
		none.text = _t("no_mcm")
		none.add_theme_color_override("font_color", Color(0.55, 0.60, 0.66))
		_mod_details_box.add_child(none)
		return

	for spec in list:
		_add_mcm_row(mid, spec)

func _add_mcm_row(mid: String, spec: Dictionary) -> void:
	var key: String = spec["key"]
	var stype: String = str(spec.get("type", "bool"))
	var label_txt: String = str(spec.get("label", key))
	var desc_txt: String = str(spec.get("description", ""))
	var cur_val = _se.call("get_setting", mid, key, spec.get("default"))

	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 3)
	_mod_details_box.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)

	if stype == "bool":
		var cb := CheckBox.new()
		cb.text = label_txt
		cb.button_pressed = bool(cur_val)
		cb.toggled.connect(func(v: bool): _se.call("set_setting", mid, key, v))
		row.add_child(cb)
	elif stype == "float" or stype == "int":
		var lbl := Label.new()
		lbl.text = label_txt
		lbl.custom_minimum_size = Vector2(210, 0)
		row.add_child(lbl)

		var slider := HSlider.new()
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.min_value = float(spec.get("min", 0.0))
		slider.max_value = float(spec.get("max", 100.0))
		slider.step = float(spec.get("step", 1.0 if stype == "int" else 0.1))
		slider.value = float(cur_val)
		row.add_child(slider)

		var v_lbl := Label.new()
		v_lbl.custom_minimum_size = Vector2(60, 0)
		v_lbl.text = str(int(slider.value)) if stype == "int" else ("%.2f" % slider.value)
		row.add_child(v_lbl)

		slider.value_changed.connect(func(val: float):
			var final_v = int(round(val)) if stype == "int" else val
			v_lbl.text = str(final_v) if stype == "int" else ("%.2f" % final_v)
			_se.call("set_setting", mid, key, final_v)
		)
	elif stype == "choice":
		var lbl := Label.new()
		lbl.text = label_txt
		lbl.custom_minimum_size = Vector2(210, 0)
		row.add_child(lbl)

		var opt := OptionButton.new()
		var options: Array = spec.get("options", [])
		for o in options:
			opt.add_item(str(o))
		var sel := options.find(str(cur_val))
		if sel >= 0:
			opt.select(sel)
		opt.item_selected.connect(func(i: int):
			if i >= 0 and i < options.size():
				_se.call("set_setting", mid, key, str(options[i]))
		)
		row.add_child(opt)
	elif stype == "string":
		var lbl := Label.new()
		lbl.text = label_txt
		lbl.custom_minimum_size = Vector2(210, 0)
		row.add_child(lbl)

		var le := LineEdit.new()
		le.text = str(cur_val)
		le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		le.text_submitted.connect(func(txt: String): _se.call("set_setting", mid, key, txt))
		row.add_child(le)
	elif stype == "action":
		var btn := Button.new()
		btn.text = label_txt
		btn.pressed.connect(func():
			var cb = spec.get("callback")
			if cb is Callable and cb.is_valid():
				cb.call(true)
		)
		row.add_child(btn)

	if desc_txt != "":
		var d := Label.new()
		d.text = "    " + desc_txt
		d.add_theme_font_size_override("font_size", 11)
		d.add_theme_color_override("font_color", Color(0.58, 0.64, 0.70))
		card.add_child(d)

# ---------------------------------------------------------------------------
# Tab 2: Live SceneTree Inspector & Property Editor
# ---------------------------------------------------------------------------

func _build_inspector_tab() -> Control:
	var split := HSplitContainer.new()
	split.name = "Live Inspector"
	split.split_offset = 340

	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	split.add_child(left)

	var top_bar := HBoxContainer.new()
	left.add_child(top_bar)

	_tree_search = LineEdit.new()
	_tree_search.placeholder_text = _t("ph_filter_nodes")
	_tree_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree_search.text_changed.connect(func(_s): _rebuild_scene_tree())
	top_bar.add_child(_tree_search)

	_ref_btn = Button.new()
	_ref_btn.text = _t("btn_refresh")
	_ref_btn.pressed.connect(_rebuild_scene_tree)
	top_bar.add_child(_ref_btn)

	_main_btn = Button.new()
	_main_btn.text = _t("btn_main")
	_main_btn.pressed.connect(func():
		var g: Node = _se.call("get_game")
		if g:
			_inspect_node(g)
	)
	top_bar.add_child(_main_btn)

	_scene_tree = Tree.new()
	_scene_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scene_tree.item_selected.connect(_on_tree_item_selected)
	left.add_child(_scene_tree)

	# Right pane: node info + property editor + methods
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	split.add_child(right)

	_inspector_header = Label.new()
	_inspector_header.text = _t("insp_hint")
	_inspector_header.add_theme_color_override("font_color", Color(0.95, 0.75, 0.28))
	_inspector_header.autowrap_mode = TextServer.AUTOWRAP_WORD
	right.add_child(_inspector_header)

	_prop_search = LineEdit.new()
	_prop_search.placeholder_text = _t("ph_filter_props")
	_prop_search.text_changed.connect(func(_s):
		if _selected_node and is_instance_valid(_selected_node):
			_inspect_node(_selected_node)
	)
	right.add_child(_prop_search)

	var right_vsplit := VSplitContainer.new()
	right_vsplit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vsplit.split_offset = 280
	right.add_child(right_vsplit)

	var prop_scroll := ScrollContainer.new()
	prop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vsplit.add_child(prop_scroll)

	_props_box = VBoxContainer.new()
	_props_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_props_box.add_theme_constant_override("separation", 4)
	prop_scroll.add_child(_props_box)

	var meth_box := VBoxContainer.new()
	right_vsplit.add_child(meth_box)

	_meth_lbl = Label.new()
	_meth_lbl.text = _t("hdr_methods")
	_meth_lbl.add_theme_color_override("font_color", Color(0.68, 0.78, 0.85))
	meth_box.add_child(_meth_lbl)

	_methods_list = ItemList.new()
	_methods_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_methods_list.item_activated.connect(_on_method_activated)
	meth_box.add_child(_methods_list)

	return split

func _rebuild_scene_tree() -> void:
	if _scene_tree == null:
		return
	_scene_tree.clear()
	_tree_item_to_node.clear()
	var filter := _tree_search.text.strip_edges().to_lower() if _tree_search else ""
	var root_item := _scene_tree.create_item()
	root_item.set_text(0, "/root")
	_tree_item_to_node[root_item] = get_tree().root

	for child in get_tree().root.get_children():
		_populate_tree_item(root_item, child, filter, 0)

func _populate_tree_item(parent_item: TreeItem, node: Node, filter: String, depth: int) -> bool:
	if depth > 5:
		return false
	var scr: Script = node.get_script()
	var sp := scr.resource_path.get_file() if scr != null else ""
	var text := "%s (%s)%s" % [node.name, node.get_class(), ("  [" + sp + "]") if sp != "" else ""]

	var self_match := (filter == "" or filter in text.to_lower() or (scr != null and filter in scr.resource_path.to_lower()))
	var item := _scene_tree.create_item(parent_item)
	item.set_text(0, text)
	_tree_item_to_node[item] = node
	if scr != null:
		item.set_custom_color(0, Color(0.95, 0.82, 0.45))

	var any_child := false
	var limit := 45
	var count := 0
	for c in node.get_children():
		if count >= limit:
			var trunc := _scene_tree.create_item(item)
			trunc.set_text(0, "... (+%d more children)" % (node.get_child_count() - count))
			break
		if _populate_tree_item(item, c, filter, depth + 1):
			any_child = true
		count += 1

	if not self_match and not any_child:
		item.free()
		_tree_item_to_node.erase(item)
		return false

	if depth >= 1 and filter == "":
		item.collapsed = true
	return true

func _on_tree_item_selected() -> void:
	var item := _scene_tree.get_selected()
	if item == null or not _tree_item_to_node.has(item):
		return
	var node = _tree_item_to_node[item]
	if is_instance_valid(node):
		_inspect_node(node)

func _inspect_node(node: Node) -> void:
	_selected_node = node
	var scr: Script = node.get_script()
	var sp := scr.resource_path if scr != null else "(no script)"
	_inspector_header.text = "%s  |  Class: %s  |  Script: %s" % [str(node.get_path()), node.get_class(), sp]

	for c in _props_box.get_children():
		c.queue_free()
	_methods_list.clear()

	var q := _prop_search.text.strip_edges().to_lower() if _prop_search else ""

	# Properties (script properties first if script exists, otherwise node properties)
	var prop_list: Array = scr.get_script_property_list() if scr != null else node.get_property_list()
	var shown := 0
	for p in prop_list:
		var pn := str(p.get("name", ""))
		if pn == "" or pn.ends_with(".gd") or pn.ends_with(".gdc"):
			continue
		if q != "" and not (q in pn.to_lower()):
			continue
		if shown >= 80:
			var more := Label.new()
			more.text = "... showing first 80 matching properties (use filter to narrow)"
			more.add_theme_color_override("font_color", Color(0.65, 0.70, 0.75))
			_props_box.add_child(more)
			break
		_add_property_editor_row(node, pn, node.get(pn))
		shown += 1

	# Methods
	if scr != null:
		for m in scr.get_script_method_list():
			var mn := str(m.get("name", ""))
			if q != "" and not (q in mn.to_lower()):
				continue
			var args := []
			for a in m.get("args", []):
				args.append(str(a.get("name", "")))
			var sig := "%s(%s)" % [mn, ", ".join(args)]
			var idx := _methods_list.add_item(sig)
			_methods_list.set_item_metadata(idx, mn)

func _add_property_editor_row(node: Node, prop_name: String, val: Variant) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_props_box.add_child(row)

	var name_lbl := Label.new()
	name_lbl.text = prop_name
	name_lbl.custom_minimum_size = Vector2(210, 0)
	name_lbl.clip_text = true
	row.add_child(name_lbl)

	if val is bool:
		var chk := CheckBox.new()
		chk.button_pressed = val
		chk.text = "true" if val else "false"
		chk.toggled.connect(func(nv: bool):
			if is_instance_valid(node):
				node.set(prop_name, nv)
				chk.text = "true" if nv else "false"
		)
		row.add_child(chk)
	elif val is int or val is float or val is String:
		var le := LineEdit.new()
		le.text = str(val)
		le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(le)

		var set_btn := Button.new()
		set_btn.text = _t("btn_set")
		set_btn.pressed.connect(func():
			if not is_instance_valid(node):
				return
			var txt := le.text.strip_edges()
			if val is int:
				node.set(prop_name, int(txt))
			elif val is float:
				node.set(prop_name, float(txt))
			else:
				node.set(prop_name, txt)
			_se.call("log_msg", "INFO", "Inspector", "Set %s.%s = %s" % [node.name, prop_name, txt])
		)
		row.add_child(set_btn)
	else:
		var ro := Label.new()
		ro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ro.clip_text = true
		ro.add_theme_color_override("font_color", Color(0.62, 0.68, 0.75))
		if val is Array:
			ro.text = "Array[%d]" % val.size()
		elif val is Dictionary:
			ro.text = "Dictionary[%d]" % val.size()
		elif val is Object:
			ro.text = "<%s>" % val.get_class()
		else:
			ro.text = str(val).substr(0, 72)
		row.add_child(ro)

func _on_method_activated(idx: int) -> void:
	var mn := str(_methods_list.get_item_metadata(idx))
	if _console_in:
		_console_in.text = "selected.%s()" % mn
		_tabs.current_tab = 3
		_console_in.grab_focus()

# ---------------------------------------------------------------------------
# Tab 3: Modder Tools & Quick Sandbox
# ---------------------------------------------------------------------------

func _build_tools_tab() -> Control:
	var scroll := ScrollContainer.new()
	scroll.name = "Modder Tools"

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(vbox)

	# Live battlefield telemetry
	_tel_hdr = Label.new()
	_tel_hdr.text = _t("hdr_telemetry")
	_tel_hdr.add_theme_color_override("font_color", Color(0.95, 0.75, 0.28))
	vbox.add_child(_tel_hdr)

	_stats_label = Label.new()
	_stats_label.text = _t("collecting_telemetry")
	vbox.add_child(_stats_label)

	vbox.add_child(HSeparator.new())

	# Time Scale Controls
	_ts_hdr = Label.new()
	_ts_hdr.text = _t("hdr_timescale")
	_ts_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	vbox.add_child(_ts_hdr)

	var ts_row := HBoxContainer.new()
	ts_row.add_theme_constant_override("separation", 8)
	vbox.add_child(ts_row)

	for preset in [0.0, 0.25, 0.5, 1.0, 2.0, 4.0]:
		var b := Button.new()
		b.text = _t("btn_pause") if preset == 0.0 else ("%sx" % str(preset))
		if preset == 0.0:
			_pause_btn = b
		b.pressed.connect(func():
			Engine.time_scale = preset
			_timescale_slider.value = preset
			_timescale_val_lbl.text = "%.2fx" % preset
		)
		ts_row.add_child(b)

	_timescale_slider = HSlider.new()
	_timescale_slider.min_value = 0.0
	_timescale_slider.max_value = 4.0
	_timescale_slider.step = 0.05
	_timescale_slider.value = Engine.time_scale
	_timescale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timescale_slider.value_changed.connect(func(v: float):
		Engine.time_scale = v
		_timescale_val_lbl.text = "%.2fx" % v
	)
	ts_row.add_child(_timescale_slider)

	_timescale_val_lbl = Label.new()
	_timescale_val_lbl.text = "1.00x"
	_timescale_val_lbl.custom_minimum_size = Vector2(54, 0)
	ts_row.add_child(_timescale_val_lbl)

	vbox.add_child(HSeparator.new())

	# Live Camera Controls (wired to Defilade Main)
	_cam_hdr = Label.new()
	_cam_hdr.text = _t("hdr_camera")
	_cam_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	vbox.add_child(_cam_hdr)

	var pitch_row := HBoxContainer.new()
	vbox.add_child(pitch_row)
	_pitch_lbl = Label.new()
	_pitch_lbl.text = _t("lbl_cam_pitch")
	_pitch_lbl.custom_minimum_size = Vector2(180, 0)
	pitch_row.add_child(_pitch_lbl)
	_pitch_slider = HSlider.new()
	_pitch_slider.min_value = 15.0
	_pitch_slider.max_value = 85.0
	_pitch_slider.step = 0.5
	_pitch_slider.value = 35.26
	_pitch_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pitch_slider.value_changed.connect(func(v: float):
		_pitch_val_lbl.text = "%.1f°" % v
		var g: Node = _se.call("get_game")
		if g and g.has_method("set_cam_pitch"):
			g.call("set_cam_pitch", v)
	)
	pitch_row.add_child(_pitch_slider)
	_pitch_val_lbl = Label.new()
	_pitch_val_lbl.text = "35.3°"
	_pitch_val_lbl.custom_minimum_size = Vector2(54, 0)
	pitch_row.add_child(_pitch_val_lbl)

	var zoom_row := HBoxContainer.new()
	vbox.add_child(zoom_row)
	_zoom_lbl = Label.new()
	_zoom_lbl.text = _t("lbl_cam_zoom")
	_zoom_lbl.custom_minimum_size = Vector2(180, 0)
	zoom_row.add_child(_zoom_lbl)
	_zoom_slider = HSlider.new()
	_zoom_slider.min_value = 8.0
	_zoom_slider.max_value = 160.0
	_zoom_slider.step = 1.0
	_zoom_slider.value = 33.0
	_zoom_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zoom_slider.value_changed.connect(func(v: float):
		_zoom_val_lbl.text = "%.0f" % v
		var g: Node = _se.call("get_game")
		if g:
			g.set("_zoom_to", v)
			g.set("_cam_zoom", v)
	)
	zoom_row.add_child(_zoom_slider)
	_zoom_val_lbl = Label.new()
	_zoom_val_lbl.text = "33"
	_zoom_val_lbl.custom_minimum_size = Vector2(54, 0)
	zoom_row.add_child(_zoom_val_lbl)

	vbox.add_child(HSeparator.new())

	# Built-in Defilade Tuning Panels & Modder Utilities
	_util_hdr = Label.new()
	_util_hdr.text = _t("hdr_utilities")
	_util_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	vbox.add_child(_util_hdr)

	var util_row := HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 8)
	vbox.add_child(util_row)

	for panel_name in ["RtsPanel", "DevPanel", "ExplosionPanel"]:
		var b := Button.new()
		b.text = "Toggle " + panel_name
		b.pressed.connect(func():
			var g: Node = _se.call("get_game")
			if g and g.has_node(panel_name):
				var p := g.get_node(panel_name)
				var cur := bool(p.get("_open"))
				if p.has_method("set_open"):
					p.call("set_open", not cur)
					_tools_status_lbl.text = "%s -> %s" % [panel_name, "OPEN" if not cur else "CLOSED"]
		)
		util_row.add_child(b)

	_bp_hdr = Label.new()
	_bp_hdr.text = _t("hdr_battle_process")
	_bp_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	vbox.add_child(_bp_hdr)

	var bp_row := HBoxContainer.new()
	bp_row.add_theme_constant_override("separation", 10)
	vbox.add_child(bp_row)

	_bp_mode_lbl = Label.new()
	_bp_mode_lbl.text = _t("lbl_bp_mode")
	_bp_mode_lbl.custom_minimum_size = Vector2(180, 0)
	bp_row.add_child(_bp_mode_lbl)

	_bp_mode_opt = OptionButton.new()
	_bp_mode_opt.item_selected.connect(func(idx: int):
		if _updating_bp_ui or _se == null:
			return
		if idx >= 0 and idx < _BP_MODES.size() and _se.has_method("set_battle_process_mode"):
			_se.call("set_battle_process_mode", str(_BP_MODES[idx]))
			_refresh_battle_process_ui()
	)
	bp_row.add_child(_bp_mode_opt)

	_bp_status_lbl = Label.new()
	_bp_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_bp_status_lbl.add_theme_font_size_override("font_size", 12)
	_bp_status_lbl.add_theme_color_override("font_color", Color(0.70, 0.78, 0.84))
	vbox.add_child(_bp_status_lbl)

	_refresh_battle_process_ui()

	_dock_hdr = Label.new()
	_dock_hdr.text = _t("hdr_dock_overlay")
	_dock_hdr.add_theme_color_override("font_color", Color(0.90, 0.76, 0.42))
	vbox.add_child(_dock_hdr)

	var dock_row := HBoxContainer.new()
	dock_row.add_theme_constant_override("separation", 12)
	vbox.add_child(dock_row)

	var cfg_dict: Dictionary = _se.get("config")
	_dock_vis_chk = CheckBox.new()
	_dock_vis_chk.text = _t("chk_show_dock")
	_dock_vis_chk.button_pressed = bool(cfg_dict.get("show_corner_badge", true))
	_dock_vis_chk.toggled.connect(func(on: bool):
		_set_dock_visible(on)
	)
	dock_row.add_child(_dock_vis_chk)

	_fade_chk = CheckBox.new()
	_fade_chk.text = _t("chk_auto_fade")
	_fade_chk.button_pressed = bool(cfg_dict.get("dock_auto_fade", true))
	_fade_chk.toggled.connect(func(on: bool):
		var c: Dictionary = _se.get("config")
		c["dock_auto_fade"] = on
		_se.call("save_config")
	)
	dock_row.add_child(_fade_chk)

	_toast_chk = CheckBox.new()
	_toast_chk.text = _t("chk_show_toasts")
	_toast_chk.button_pressed = bool(cfg_dict.get("show_toasts", true))
	_toast_chk.toggled.connect(func(on: bool):
		var c: Dictionary = _se.get("config")
		c["show_toasts"] = on
		_se.call("save_config")
	)
	dock_row.add_child(_toast_chk)

	_reset_dock_btn = Button.new()
	_reset_dock_btn.text = _t("btn_reset_dock")
	_reset_dock_btn.pressed.connect(func():
		reset_dock_position()
		if _tools_status_lbl:
			_tools_status_lbl.text = _t("msg_dock_reset")
	)
	dock_row.add_child(_reset_dock_btn)

	var util_row2 := HBoxContainer.new()
	util_row2.add_theme_constant_override("separation", 8)
	vbox.add_child(util_row2)

	_dump_full_btn = Button.new()
	_dump_full_btn.text = _t("btn_export_api")
	_dump_full_btn.pressed.connect(func():
		var out_p: String = _se.call("dump_game_api", "defilade_api_dump.json")
		_tools_status_lbl.text = _t("msg_dumped_api") % out_p
	)
	util_row2.add_child(_dump_full_btn)

	_open_dumps_btn = Button.new()
	_open_dumps_btn.text = _t("btn_open_dumps")
	_open_dumps_btn.pressed.connect(func():
		var d: String = str(_se.get("se_dir")).path_join("dumps")
		DirAccess.make_dir_recursive_absolute(d)
		OS.shell_open(d)
	)
	util_row2.add_child(_open_dumps_btn)

	_reload_lang_btn = Button.new()
	_reload_lang_btn.text = _t("btn_reload_lang")
	_reload_lang_btn.pressed.connect(func():
		var ok: bool = bool(_se.call("reload_game_language", false)) if _se.has_method("reload_game_language") else false
		var cur_l: String = str(_se.call("get_game_language")) if _se.has_method("get_game_language") else "?"
		if _tools_status_lbl:
			_tools_status_lbl.text = (_t("msg_lang_reloaded") % cur_l) if ok else _t("msg_lang_failed")
	)
	util_row2.add_child(_reload_lang_btn)

	_tools_status_lbl = Label.new()
	_tools_status_lbl.text = ""
	_tools_status_lbl.add_theme_color_override("font_color", Color(0.55, 0.90, 0.65))
	vbox.add_child(_tools_status_lbl)

	return scroll

func _refresh_battle_process_ui() -> void:
	if _se == null:
		return
	var platform_split: bool = bool(_se.call("get_game_split_default")) if _se.has_method("get_game_split_default") else false
	if _bp_mode_opt != null:
		_updating_bp_ui = true
		_bp_mode_opt.clear()
		_bp_mode_opt.add_item(_t("bp_auto"))
		_bp_mode_opt.add_item(_t("bp_one"))
		_bp_mode_opt.add_item(_t("bp_two"))
		var cur_mode: String = str(_se.call("get_battle_process_mode")) if _se.has_method("get_battle_process_mode") else "auto"
		var idx: int = _BP_MODES.find(cur_mode)
		_bp_mode_opt.select(idx if idx >= 0 else 0)
		_bp_mode_opt.disabled = not platform_split
		_updating_bp_ui = false
	if _bp_status_lbl != null:
		var cur_mode2: String = str(_se.call("get_battle_process_mode")) if _se.has_method("get_battle_process_mode") else "auto"
		var will_two: bool = bool(_se.call("will_next_solo_use_two_processes")) if _se.has_method("will_next_solo_use_two_processes") else false
		if not platform_split:
			_bp_status_lbl.text = _t("bp_status_one_platform")
			_bp_status_lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.80))
		elif will_two:
			_bp_status_lbl.text = _t("bp_status_two")
			_bp_status_lbl.add_theme_color_override("font_color", Color(0.55, 0.90, 0.68))
		elif cur_mode2 == "one":
			_bp_status_lbl.text = _t("bp_status_one_forced")
			_bp_status_lbl.add_theme_color_override("font_color", Color(0.86, 0.78, 0.50))
		else:
			var blockers: Array = _se.call("get_mods_needing_one_process") if _se.has_method("get_mods_needing_one_process") else []
			var shown: Array = blockers.slice(0, 4)
			var suffix: String = (" (+%d)" % (blockers.size() - 4)) if blockers.size() > 4 else ""
			_bp_status_lbl.text = _t("bp_status_one_blocked") % (", ".join(shown) + suffix)
			_bp_status_lbl.add_theme_color_override("font_color", Color(0.86, 0.78, 0.50))

# ---------------------------------------------------------------------------
# Tab 4: Live GDScript Expression Console
# ---------------------------------------------------------------------------

func _build_console_tab() -> Control:
	var vbox := VBoxContainer.new()
	vbox.name = "Console"
	vbox.add_theme_constant_override("separation", 6)

	_console_hint_lbl = Label.new()
	_console_hint_lbl.text = _t("lbl_console_hint")
	_console_hint_lbl.add_theme_color_override("font_color", Color(0.68, 0.78, 0.85))
	vbox.add_child(_console_hint_lbl)

	var presets := HBoxContainer.new()
	presets.add_theme_constant_override("separation", 6)
	vbox.add_child(presets)
	for expr_txt in ["game.soldiers.size()", "game.squads.size()", "game.vehicles.size()", "game.cam_pitch", "se.mod_order"]:
		var pb := Button.new()
		pb.text = expr_txt
		pb.pressed.connect(func(): _run_console(expr_txt))
		presets.add_child(pb)

	_console_out = RichTextLabel.new()
	_console_out.bbcode_enabled = true
	_console_out.scroll_following = true
	_console_out.selection_enabled = true
	_console_out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_console_out.append_text(_t("console_ready"))
	vbox.add_child(_console_out)

	var in_row := HBoxContainer.new()
	vbox.add_child(in_row)

	_console_in = LineEdit.new()
	_console_in.placeholder_text = _t("ph_console_in")
	_console_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_console_in.text_submitted.connect(_run_console)
	_console_in.gui_input.connect(_on_console_input_key)
	in_row.add_child(_console_in)

	_console_run_btn = Button.new()
	_console_run_btn.text = _t("btn_eval")
	_console_run_btn.pressed.connect(func(): _run_console(_console_in.text))
	in_row.add_child(_console_run_btn)

	return vbox

func _on_console_input_key(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not _console_history.is_empty():
		if ev.keycode == KEY_UP:
			_history_idx = clampi(_history_idx + 1, 0, _console_history.size() - 1)
			_console_in.text = _console_history[_console_history.size() - 1 - _history_idx]
			_console_in.caret_column = _console_in.text.length()
		elif ev.keycode == KEY_DOWN:
			_history_idx = clampi(_history_idx - 1, -1, _console_history.size() - 1)
			_console_in.text = "" if _history_idx < 0 else _console_history[_console_history.size() - 1 - _history_idx]
			_console_in.caret_column = _console_in.text.length()

func _run_console(code: String) -> void:
	var trimmed := code.strip_edges()
	if trimmed == "":
		return
	_console_history.append(trimmed)
	_history_idx = -1
	_console_in.clear()

	_console_out.append_text("[color=#8bb8e8]> %s[/color]\n" % trimmed)
	var res: Dictionary = _se.call("eval_expression", trimmed, _selected_node)
	if res.get("ok", false):
		_console_out.append_text("  [color=#8ee69c]%s[/color]\n" % str(res.get("text", "")))
	else:
		_console_out.append_text("  [color=#ff7878]%s[/color]\n" % str(res.get("text", "")))

# ---------------------------------------------------------------------------
# Tab 5: Live Log Viewer
# ---------------------------------------------------------------------------

func _build_logs_tab() -> Control:
	var vbox := VBoxContainer.new()
	vbox.name = "Logs"
	vbox.add_theme_constant_override("separation", 6)

	var bar := HBoxContainer.new()
	vbox.add_child(bar)

	_log_filter = LineEdit.new()
	_log_filter.placeholder_text = _t("ph_filter_logs")
	_log_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_filter.text_changed.connect(func(_s): _refresh_logs())
	bar.add_child(_log_filter)

	_log_level_opt = OptionButton.new()
	for lv in ["ALL", "INFO", "WARN", "ERROR"]:
		_log_level_opt.add_item(lv)
	_log_level_opt.item_selected.connect(func(_i): _refresh_logs())
	bar.add_child(_log_level_opt)

	_log_copy_btn = Button.new()
	_log_copy_btn.text = _t("btn_copy_all")
	_log_copy_btn.pressed.connect(func():
		DisplayServer.clipboard_set("\n".join(_se.get("log_lines")))
	)
	bar.add_child(_log_copy_btn)

	_log_view = RichTextLabel.new()
	_log_view.bbcode_enabled = true
	_log_view.scroll_following = true
	_log_view.selection_enabled = true
	_log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_log_view)

	return vbox

func _on_log_added(_line: String) -> void:
	if _is_open:
		_refresh_logs()

func _refresh_logs() -> void:
	if _log_view == null:
		return
	var q := _log_filter.text.strip_edges().to_lower() if _log_filter else ""
	var lv := _log_level_opt.get_item_text(_log_level_opt.selected) if _log_level_opt else "ALL"
	_log_view.clear()
	for line in _se.get("log_lines"):
		var s := str(line)
		if lv != "ALL" and not (("[%s]" % lv) in s):
			continue
		if q != "" and not (q in s.to_lower()):
			continue
		if "[ERROR]" in s:
			_log_view.append_text("[color=#ff7878]%s[/color]\n" % s)
		elif "[WARN]" in s:
			_log_view.append_text("[color=#f0c250]%s[/color]\n" % s)
		else:
			_log_view.append_text("%s\n" % s)

# ---------------------------------------------------------------------------
# Centralized Collapsible, Draggable Mod Dock & Toast Stack (v1.1.0)
# ---------------------------------------------------------------------------

func _build_mod_dock() -> void:
	_dock_root = Control.new()
	_dock_root.name = "ModDock"
	_dock_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cfg_dict: Dictionary = _se.get("config")
	var saved_pos = cfg_dict.get("dock_pos", [260.0, 12.0])
	var dx: float = 260.0
	var dy: float = 12.0
	if saved_pos is Array and saved_pos.size() >= 2:
		dx = float(saved_pos[0])
		dy = float(saved_pos[1])
	_dock_root.position = _clamp_dock_pos(Vector2(dx, dy))
	_dock_root.visible = bool(cfg_dict.get("show_corner_badge", true))
	_root_ctrl.add_child(_dock_root)

	_dock_btn = Button.new()
	_dock_btn.name = "ModDockPill"
	_dock_btn.text = _t("dock_pill") % [0, "v"]
	_dock_btn.custom_minimum_size = Vector2(114, 24)
	_dock_btn.focus_mode = Control.FOCUS_NONE
	_dock_btn.tooltip_text = _t("dock_tooltip")
	_dock_btn.add_theme_font_size_override("font_size", 12)
	var pill_n := StyleBoxFlat.new()
	pill_n.bg_color = Color(0.08, 0.095, 0.11, 0.88)
	pill_n.border_color = Color(0.76, 0.58, 0.22, 0.85)
	pill_n.set_border_width_all(1)
	pill_n.set_corner_radius_all(4)
	pill_n.content_margin_left = 10
	pill_n.content_margin_right = 10
	pill_n.content_margin_top = 3
	pill_n.content_margin_bottom = 3
	var pill_h: StyleBoxFlat = pill_n.duplicate()
	pill_h.bg_color = Color(0.14, 0.17, 0.20, 0.96)
	pill_h.border_color = Color(0.96, 0.76, 0.28, 1.0)
	_dock_btn.add_theme_stylebox_override("normal", pill_n)
	_dock_btn.add_theme_stylebox_override("hover", pill_h)
	_dock_btn.add_theme_stylebox_override("pressed", pill_h)
	_dock_btn.add_theme_color_override("font_color", Color(0.95, 0.88, 0.70))
	_dock_btn.gui_input.connect(_on_dock_btn_gui_input)
	_dock_btn.mouse_entered.connect(func(): _dock_hover = true)
	_dock_btn.mouse_exited.connect(func(): _dock_hover = false)
	_dock_root.add_child(_dock_btn)

	_dock_popup = PanelContainer.new()
	_dock_popup.name = "ModDockDrawer"
	_dock_popup.visible = false
	_dock_popup.custom_minimum_size = Vector2(248, 0)
	_dock_popup.mouse_filter = Control.MOUSE_FILTER_STOP
	var pop_sb := StyleBoxFlat.new()
	pop_sb.bg_color = Color(0.075, 0.088, 0.102, 0.96)
	pop_sb.border_color = Color(0.78, 0.60, 0.22, 0.92)
	pop_sb.set_border_width_all(1)
	pop_sb.set_corner_radius_all(5)
	pop_sb.set_content_margin_all(7)
	_dock_popup.add_theme_stylebox_override("panel", pop_sb)
	_dock_popup.mouse_entered.connect(func(): _dock_hover = true)
	_dock_popup.mouse_exited.connect(func(): _dock_hover = false)
	_dock_root.add_child(_dock_popup)

	_dock_list_box = VBoxContainer.new()
	_dock_list_box.add_theme_constant_override("separation", 4)
	_dock_popup.add_child(_dock_list_box)

func _build_toast_stack() -> void:
	_toast_box = VBoxContainer.new()
	_toast_box.name = "ModToastStack"
	_toast_box.anchor_left = 0.5
	_toast_box.anchor_right = 0.5
	_toast_box.anchor_top = 0.0
	_toast_box.anchor_bottom = 0.0
	_toast_box.offset_left = -230.0
	_toast_box.offset_right = 230.0
	_toast_box.offset_top = 106.0
	_toast_box.offset_bottom = 340.0
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.add_theme_constant_override("separation", 6)
	_root_ctrl.add_child(_toast_box)

func _clamp_dock_pos(pos: Vector2) -> Vector2:
	var vp := get_viewport()
	if vp == null:
		return pos
	var sz: Vector2 = vp.get_visible_rect().size
	if sz.x < 200.0 or sz.y < 120.0:
		return pos
	var bw: float = maxf(_dock_btn.size.x if _dock_btn != null else 120.0, 114.0)
	var bh: float = maxf(_dock_btn.size.y if _dock_btn != null else 24.0, 24.0)
	return Vector2(clampf(pos.x, 4.0, sz.x - bw - 4.0), clampf(pos.y, 4.0, sz.y - bh - 4.0))

func _on_viewport_resized() -> void:
	if _dock_root != null:
		_dock_root.position = _clamp_dock_pos(_dock_root.position)
		if _dock_open:
			_position_dock_popup()

func reset_dock_position() -> void:
	var def_pos := Vector2(260.0, 12.0)
	if _dock_root != null:
		_dock_root.position = _clamp_dock_pos(def_pos)
	var c: Dictionary = _se.get("config")
	c["dock_pos"] = [def_pos.x, def_pos.y]
	_se.call("save_config")
	if _dock_open:
		_position_dock_popup()

func _set_dock_visible(on: bool) -> void:
	if _dock_root != null:
		_dock_root.visible = on
	if not on:
		_set_dock_open(false)
	var c: Dictionary = _se.get("config")
	c["show_corner_badge"] = on
	_se.call("save_config")
	if _dock_vis_chk != null and _dock_vis_chk.button_pressed != on:
		_dock_vis_chk.set_pressed_no_signal(on)

func _set_dock_open(open: bool) -> void:
	_dock_open = open
	if _dock_popup != null:
		_dock_popup.visible = open
	_update_dock_pill_text()
	if open:
		_rebuild_dock_drawer()
		call_deferred("_position_dock_popup")

func _position_dock_popup() -> void:
	if _dock_root == null or _dock_popup == null or _dock_btn == null:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var vsz: Vector2 = vp.get_visible_rect().size
	var pmin: Vector2 = _dock_popup.get_combined_minimum_size()
	var pw: float = maxf(pmin.x, 248.0)
	var ph: float = maxf(pmin.y, 40.0)
	var bw: float = maxf(_dock_btn.size.x, 114.0)
	var bh: float = maxf(_dock_btn.size.y, 24.0)

	var ox: float = 0.0
	if _dock_root.position.x + pw > vsz.x - 8.0:
		ox = bw - pw
	var oy: float = bh + 4.0
	if _dock_root.position.y + oy + ph > vsz.y - 8.0:
		oy = -ph - 4.0
	_dock_popup.position = Vector2(ox, oy)

func _on_dock_btn_gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_set_dock_open(false)
			toggle_menu()
			get_viewport().set_input_as_handled()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dock_mouse_down = true
				_dock_dragging = false
				_dock_press_pos = mb.global_position
				_dock_orig_pos = _dock_root.position
			elif _dock_mouse_down:
				_dock_mouse_down = false
				if _dock_dragging:
					_dock_dragging = false
					var c: Dictionary = _se.get("config")
					c["dock_pos"] = [_dock_root.position.x, _dock_root.position.y]
					_se.call("save_config")
				else:
					_set_dock_open(not _dock_open)
			get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion and _dock_mouse_down:
		var mm: InputEventMouseMotion = ev
		var delta_v: Vector2 = mm.global_position - _dock_press_pos
		if not _dock_dragging and delta_v.length() > 6.0:
			_dock_dragging = true
		if _dock_dragging:
			_dock_root.position = _clamp_dock_pos(_dock_orig_pos + delta_v)
			if _dock_open:
				_position_dock_popup()
			get_viewport().set_input_as_handled()

func _tick_dock_alpha(delta: float) -> void:
	if _dock_root == null or not _dock_root.visible:
		return
	var auto_fade: bool = bool(_se.get("config").get("dock_auto_fade", true))
	var target_a: float = 1.0 if (not auto_fade or _dock_hover or _dock_open or _dock_dragging or _is_open) else 0.48
	_dock_root.modulate.a = lerpf(_dock_root.modulate.a, target_a, clampf(delta * 10.0, 0.0, 1.0))

func _make_dock_item_btn(label_txt: String, hk_txt: String, accent: Color, cb: Callable) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(232, 26)
	btn.text = ""
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_right = -8.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(row)

	var l := Label.new()
	l.text = label_txt
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", accent)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)

	if not hk_txt.is_empty():
		var hk := Label.new()
		hk.text = "[%s]" % hk_txt
		hk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hk.add_theme_font_size_override("font_size", 11)
		hk.add_theme_color_override("font_color", Color(0.92, 0.74, 0.30))
		hk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(hk)

	btn.pressed.connect(func():
		_set_dock_open(false)
		if cb.is_valid():
			cb.call()
	)
	return btn

func _rebuild_dock_drawer() -> void:
	if _dock_list_box == null:
		return
	for ch in _dock_list_box.get_children():
		ch.queue_free()

	# Header info
	var hdr := Label.new()
	hdr.text = _t("dock_header") % str(_se.get("SE_VERSION"))
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", Color(0.62, 0.72, 0.80))
	_dock_list_box.add_child(hdr)

	# Core Mod Menu entry (always present)
	_dock_list_box.add_child(_make_dock_item_btn(_t("dock_open_menu"), "F9", Color(0.98, 0.82, 0.36), func(): set_menu_open(true)))

	# Registered mod quick buttons
	var qbs = _se.get("registered_quick_buttons")
	if qbs is Array and not (qbs as Array).is_empty():
		_dock_list_box.add_child(HSeparator.new())
		for item in qbs:
			if not (item is Dictionary):
				continue
			var lbl: String = str(item.get("label", item.get("mod_id", "Mod")))
			var hk: String = str(item.get("hotkey", ""))
			var cb = item.get("callable")
			if cb is Callable and (cb as Callable).is_valid():
				_dock_list_box.add_child(_make_dock_item_btn(lbl, hk, Color(0.90, 0.94, 0.97), cb))

	# Compact utility footer (Reload | Hide Dock)
	_dock_list_box.add_child(HSeparator.new())
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 6)
	_dock_list_box.add_child(foot)

	var rel := Button.new()
	rel.text = _t("btn_reload_mods")
	rel.focus_mode = Control.FOCUS_NONE
	rel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rel.add_theme_font_size_override("font_size", 11)
	rel.pressed.connect(func():
		_set_dock_open(false)
		_se.call("reload_all_mods")
		_se.call("show_toast", "DefiladeSE", _t("toast_reloaded"), "success", 2.5)
	)
	foot.add_child(rel)

	var hide_b := Button.new()
	hide_b.text = _t("dock_hide")
	hide_b.focus_mode = Control.FOCUS_NONE
	hide_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hide_b.add_theme_font_size_override("font_size", 11)
	hide_b.pressed.connect(func():
		_set_dock_visible(false)
		_se.call("show_toast", "DefiladeSE", _t("toast_dock_hidden"), "info", 3.5)
	)
	foot.add_child(hide_b)

func _update_dock_pill_text() -> void:
	if _dock_btn == null:
		return
	var loaded: int = 0
	var mods_dict = _se.get("mods")
	if mods_dict is Dictionary:
		for mid in mods_dict.keys():
			if str(mods_dict[mid].get("status", "")) == "loaded":
				loaded += 1
	var arrow: String = "^" if _dock_open else "v"
	_dock_btn.text = _t("dock_pill") % [loaded, arrow]

func _refresh_dock() -> void:
	_update_dock_pill_text()
	if _dock_open:
		_rebuild_dock_drawer()
		call_deferred("_position_dock_popup")

func _compact_toast_source(source: String) -> String:
	var s: String = source.strip_edges()
	if s.length() <= 20:
		return s
	for sep in [" & ", " - ", " (", ":"]:
		var idx: int = s.find(sep)
		if idx >= 4 and idx <= 20:
			return s.substr(0, idx).strip_edges()
	return s.left(19).strip_edges() + "..."

func _on_toast_requested(source: String, message: String, kind: String, duration: float) -> void:
	if _toast_box == null or not is_instance_valid(_toast_box):
		return
	while _toasts.size() >= MAX_TOASTS:
		var oldest: Dictionary = _toasts.pop_front()
		var op = oldest.get("panel")
		if op is Node and is_instance_valid(op):
			(op as Node).queue_free()

	var accent := Color(0.45, 0.72, 0.94, 1.0)
	if kind == "success":
		accent = Color(0.42, 0.86, 0.54, 1.0)
	elif kind == "warn":
		accent = Color(0.95, 0.75, 0.26, 1.0)
	elif kind == "error":
		accent = Color(0.96, 0.40, 0.40, 1.0)

	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.085, 0.10, 0.88)
	sb.border_color = Color(0.25, 0.30, 0.35, 0.85)
	sb.set_border_width_all(1)
	sb.border_width_left = 3
	sb.border_color = accent
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)

	var src_lbl := Label.new()
	src_lbl.text = "[%s]" % _compact_toast_source(source)
	src_lbl.add_theme_font_size_override("font_size", 11)
	src_lbl.add_theme_color_override("font_color", accent)
	src_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(src_lbl)

	var msg_lbl := Label.new()
	msg_lbl.text = message
	msg_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	msg_lbl.add_theme_font_size_override("font_size", 12)
	msg_lbl.add_theme_color_override("font_color", Color(0.93, 0.95, 0.97))
	msg_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(msg_lbl)

	_toast_box.add_child(card)
	_toasts.append({ "panel": card, "time_left": duration, "fade_time": 0.45 })

func _tick_toasts(delta: float) -> void:
	if _toasts.is_empty():
		return
	var keep: Array = []
	for t in _toasts:
		if not (t is Dictionary):
			continue
		var p = t.get("panel")
		if not (p is Control) or not is_instance_valid(p):
			continue
		var left: float = float(t.get("time_left", 0.0)) - delta
		t["time_left"] = left
		if left <= 0.0:
			(p as Control).queue_free()
			continue
		var ft: float = float(t.get("fade_time", 0.45))
		if left < ft:
			(p as Control).modulate.a = clampf(left / maxf(ft, 0.05), 0.0, 1.0)
		keep.append(t)
	_toasts = keep

# ---------------------------------------------------------------------------
# Live Telemetry Updates
# ---------------------------------------------------------------------------

func _update_status_and_stats() -> void:
	var g: Node = _se.call("get_game")
	var fps := Engine.get_frames_per_second()
	var in_match: bool = bool(_se.call("is_in_match")) if _se.has_method("is_in_match") else (bool(g.get("_menu_in_match")) if g else false)
	var s_cnt: int = g.get("soldiers").size() if (g and g.get("soldiers") is Array) else 0
	var sq_cnt: int = g.get("squads").size() if (g and g.get("squads") is Array) else 0
	var v_cnt: int = g.get("vehicles").size() if (g and g.get("vehicles") is Array) else 0

	if _status_lbl:
		_status_lbl.text = _t("status_fmt") % [
			_t("state_match_short") if in_match else _t("state_menu_short"), fps, Engine.time_scale
		]
	if _stats_label and _is_open:
		var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var objs := int(Performance.get_monitor(Performance.OBJECT_COUNT))
		var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		var mem_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		_stats_label.text = _t("stats_fmt") % [
			_t("state_match") if in_match else _t("state_menu"),
			fps, mem_mb, s_cnt, sq_cnt, v_cnt, nodes, objs, orphans
		]
