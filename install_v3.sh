#!/bin/bash

# ==========================================
# UserRenew CRM & Panel - Ultimate Edition V2
# ==========================================

GREEN="\e[32m"
PURPLE="\e[35m"
RED="\e[31m"
CYAN="\e[36m"
YELLOW="\e[33m"
RESET="\e[0m"

if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Please run as root (sudo su)${RESET}"
  exit 1
fi

if [ -d "/root/UserRenew" ] || [ -f "/usr/bin/userrenew" ]; then
    echo -e "${PURPLE}[!] UserRenew is already installed!${RESET}"
    echo -e "${CYAN}[*] Running the Management Menu...${RESET}"
    sleep 2
    userrenew
    exit 0
fi

clear
echo -e "${CYAN}====================================================${RESET}"
echo -e "${PURPLE}      Welcome to UserRenew CRM Installer V2       ${RESET}"
echo -e "${CYAN}====================================================${RESET}"
echo ""

read -p "$(echo -e ${PURPLE}"[?] Enter Telegram Bot Token: "${RESET})" BOT_TOKEN
read -p "$(echo -e ${PURPLE}"[?] Enter Panel Port (e.g., 8081): "${RESET})" PANEL_PORT
read -p "$(echo -e ${PURPLE}"[?] Enter Panel Admin Username: "${RESET})" PANEL_USER
read -p "$(echo -e ${PURPLE}"[?] Enter Panel Admin Password: "${RESET})" PANEL_PASS

echo -e "${GREEN}[+] Starting Installation...${RESET}"

apt-get update -y -qq
apt-get install -y -qq python3 python3-venv python3-pip curl wget unzip sqlite3

if ! command -v xray &> /dev/null; then
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install > /dev/null 2>&1
fi

mkdir -p /root/UserRenew
cd /root/UserRenew

# ==========================================
# 1. Panel HTML
# ==========================================
cat << 'EOF_HTML' > panel.html
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>پنل مدیریت UserRenew</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Vazirmatn:wght@400;700;900&display=swap');
        body { font-family: 'Vazirmatn', sans-serif; background-color: #09090b; color: #ffffff; overflow-x: hidden; }
        .glass-panel { background: #18181b; border: 1px solid #27272a; border-radius: 28px; padding: 24px; box-shadow: 0 10px 40px rgba(0,0,0,0.5); }
        @media (min-width: 640px) { .glass-panel { padding: 32px; } }
        input, select, textarea { 
            background: #27272a; border: 1px solid #3f3f46; color: white; width: 100%; 
            padding: 16px 20px; border-radius: 18px; margin-top: 8px; outline: none; 
            font-size: 1rem; transition: all 0.3s ease;
        }
        input:focus, select:focus, textarea:focus { border-color: #c084fc; background: #3f3f46; box-shadow: 0 0 0 4px rgba(192,132,252,0.1); }
        .checkbox-container { display: flex; items: center; gap: 10px; margin-top: 15px; cursor: pointer; }
        .checkbox-container input { width: 24px; height: 24px; margin: 0; cursor: pointer; accent-color: #c084fc; }
        .toast { position: fixed; top: 20px; left: 50%; transform: translateX(-50%) translateY(-20px); background: #c084fc; color: black; padding: 16px 32px; border-radius: 100px; z-index: 1000; opacity: 0; visibility: hidden; transition: 0.4s cubic-bezier(0.68, -0.55, 0.265, 1.55); font-weight: bold; width: max-content; max-width: 90%; text-align: center;}
        .toast.show { opacity: 1; visibility: visible; transform: translateX(-50%) translateY(0); }
        ::-webkit-scrollbar { width: 8px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background: #3f3f46; border-radius: 10px; }
        ::-webkit-scrollbar-thumb:hover { background: #c084fc; }
        .btn-primary { background: #c084fc; color: #09090b; font-weight: 900; padding: 16px; border-radius: 18px; transition: all 0.3s; width: 100%; font-size: 1.1rem; }
        .btn-primary:hover { background: #d8b4fe; transform: translateY(-2px); box-shadow: 0 10px 20px rgba(192,132,252,0.2); }
    </style>
</head>
<body>
    <div id="toast" class="toast">عملیات موفق</div>
    
    <div id="login-screen" class="min-h-screen flex items-center justify-center p-4">
        <div class="w-full max-w-md text-center glass-panel">
            <div class="w-24 h-24 rounded-full bg-[#c084fc]/10 flex items-center justify-center mx-auto mb-8 border border-[#c084fc]/30">
                <i class="fas fa-fingerprint text-5xl text-[#c084fc]"></i>
            </div>
            <h2 class="text-3xl font-black mb-8">ورود به سیستم</h2>
            <div class="space-y-5 mb-10">
                <input type="text" id="username" placeholder="نام کاربری" dir="ltr" class="text-center text-xl !m-0">
                <input type="password" id="password" placeholder="رمز عبور" dir="ltr" class="text-center text-xl !m-0">
            </div>
            <button onclick="login()" class="btn-primary">تایید و ورود</button>
        </div>
    </div>

    <div id="main-app" class="hidden max-w-4xl mx-auto p-4 pt-8 pb-24 space-y-6">
        <div class="flex justify-between items-center glass-panel !py-4 !px-6">
            <div class="text-2xl font-black text-[#c084fc] flex items-center"><i class="fas fa-bolt ml-3"></i> UserRenew</div>
            <div class="flex gap-3">
                <button onclick="openLogsModal()" title="لاگ‌های ارتباط تونل" class="w-12 h-12 rounded-full bg-[#27272a] hover:bg-[#3f3f46] text-purple-400 transition-colors flex items-center justify-center"><i class="fas fa-terminal text-xl"></i></button>
                <button onclick="openSettingsModal()" class="w-12 h-12 rounded-full bg-[#27272a] hover:bg-[#3f3f46] text-white transition-colors flex items-center justify-center"><i class="fas fa-users-cog text-xl"></i></button>
                <button onclick="logout()" class="w-12 h-12 rounded-full bg-red-500/10 text-red-500 hover:bg-red-500 hover:text-white transition-colors flex items-center justify-center"><i class="fas fa-power-off text-xl"></i></button>
            </div>
        </div>

        <div class="glass-panel">
            <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-8 border-b border-[#27272a] pb-6">
                <h3 class="text-xl font-bold flex items-center"><i class="fas fa-server ml-3 text-[#c084fc] text-2xl"></i>سرورهای متصل</h3>
                <button onclick="openServerModal()" class="w-full sm:w-auto bg-[#c084fc]/20 text-[#c084fc] hover:bg-[#c084fc] hover:text-black transition-all px-6 py-3 rounded-xl text-md font-bold border border-[#c084fc]/30 flex items-center justify-center"><i class="fas fa-plus ml-2"></i> افزودن سرور</button>
            </div>
            <div id="servers-list" class="space-y-4 max-h-[60vh] overflow-y-auto pr-2"></div>
        </div>
    </div>

    <!-- Logs Modal -->
    <div id="logs-modal" class="fixed inset-0 bg-black/95 hidden z-[100] flex items-center justify-center p-4 backdrop-blur-sm">
        <div class="w-full max-w-2xl glass-panel relative flex flex-col max-h-[85vh]">
            <button onclick="closeLogsModal()" class="absolute top-6 left-6 text-gray-400 hover:text-white"><i class="fas fa-times text-xl"></i></button>
            <h3 class="text-xl font-black mb-4 text-[#c084fc] flex items-center"><i class="fas fa-terminal ml-3"></i> لاگ زنده ارتباط ربات و تونل</h3>
            <div class="flex gap-3 mb-3">
                <button onclick="refreshLogs()" class="bg-[#27272a] hover:bg-[#3f3f46] text-xs px-3 py-1.5 rounded-lg border border-gray-700"><i class="fas fa-sync-alt ml-1"></i> بازخوانی</button>
            </div>
            <pre id="log-console" class="flex-1 bg-black/80 border border-gray-800 rounded-xl p-4 text-xs font-mono text-green-400 overflow-y-auto whitespace-pre-wrap leading-5" dir="ltr">در حال دریافت لاگ‌ها...</pre>
        </div>
    </div>

    <div id="settings-modal" class="fixed inset-0 bg-black/95 hidden z-[100] flex items-center justify-center p-4 backdrop-blur-sm">
        <div class="w-full max-w-md glass-panel relative">
            <button onclick="closeSettingsModal()" class="absolute top-6 left-6 text-gray-400 hover:text-white"><i class="fas fa-times text-xl"></i></button>
            <h3 class="text-xl font-black mb-6 text-[#c084fc] flex items-center"><i class="fas fa-users-cog ml-3"></i> مدیریت تیم ادمین‌ها</h3>
            <div class="space-y-4 mb-8">
                <div>
                    <label class="text-sm font-bold text-gray-400 ml-2">آیدی‌های عددی (Chat IDs) - با کاما جدا کنید</label>
                    <textarea id="admin-ids-input" rows="3" placeholder="12345678, 98765432" dir="ltr" class="!mt-2"></textarea>
                    <p class="text-xs text-gray-500 mt-2">تمامی این آیدی‌ها دسترسی کامل به ربات خواهند داشت.</p>
                </div>
                <div class="border-t border-[#27272a] pt-4">
                    <label class="text-sm font-bold text-[#c084fc] ml-2">اتصال به IPLimit-Guard (معافیت ۱۰ دقیقه - اختیاری)</label>
                    <input type="text" id="iplimit-url-input" placeholder="http://HUB_IP:18080" dir="ltr" class="!mt-2 text-sm font-mono">
                    <input type="password" id="iplimit-token-input" placeholder="SECRET_TOKEN" dir="ltr" class="!mt-3 text-sm font-mono">
                    <p class="text-xs text-gray-500 mt-2">برای دکمه 🛡 معافیت تست ۱۰ دقیقه روی کارت اکانت.</p>
                </div>
            </div>
            <button onclick="saveSettings()" class="btn-primary">ذخیره دسترسی‌ها</button>
        </div>
    </div>

    <div id="server-modal" class="fixed inset-0 bg-black/95 hidden z-[100] flex flex-col items-center justify-center p-4 backdrop-blur-sm overflow-y-auto">
        <div class="w-full max-w-lg glass-panel my-auto">
            <h3 class="text-2xl font-black mb-8 text-[#c084fc] flex items-center" id="server-modal-title"><i class="fas fa-server ml-3"></i> افزودن سرور جدید</h3>
            <input type="hidden" id="srv-id">
            <div class="space-y-5 mb-6">
                <div>
                    <label class="text-sm font-bold text-gray-400 ml-2">نام نمایشی</label>
                    <input type="text" id="srv-name" placeholder="مثال: سرور آلمان" class="!mt-2">
                </div>
                <div>
                    <label class="text-sm font-bold text-gray-400 ml-2">آدرس پنل (شامل پورت)</label>
                    <input type="text" id="srv-host" placeholder="https://ip:port/path" dir="ltr" class="!mt-2">
                </div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-5">
                    <div>
                        <label class="text-sm font-bold text-gray-400 ml-2">نام کاربری پنل</label>
                        <input type="text" id="srv-user" placeholder="admin" dir="ltr" class="!mt-2">
                    </div>
                    <div>
                        <label class="text-sm font-bold text-gray-400 ml-2">رمز عبور پنل</label>
                        <input type="password" id="srv-pass" placeholder="***" dir="ltr" class="!mt-2">
                    </div>
                </div>
                <div>
                    <label class="text-sm font-bold text-gray-400 ml-2">نوع پنل (نسخه)</label>
                    <select id="srv-type" class="!mt-2">
                        <option value="new">پنل جدید (3x-ui / سنایی جدید)</option>
                        <option value="old">پنل قدیمی (x-ui کلاسیک / سنایی قدیم)</option>
                    </select>
                </div>
                <div>
                    <label class="text-sm font-bold text-gray-400 ml-2">کانفیگ تونل Xray (VLESS یا VMess جهت دور زدن - اختیاری)</label>
                    <textarea id="srv-xray" rows="2" placeholder="vless://... یا vmess://..." dir="ltr" class="text-sm font-mono !mt-2"></textarea>
                </div>
                <label class="checkbox-container text-gray-300 font-bold text-sm">
                    <input type="checkbox" id="srv-allow-sell" checked onchange="toggleSubUrlField()">
                    اجازه ساخت کانفیگ جدید (فروش) روی این سرور
                </label>
                <div id="srv-sub-wrapper">
                    <label id="srv-sub-label" class="text-sm font-bold text-[#c084fc] ml-2">آدرس پایه سابسکریپشن (الزامی برای فروش)</label>
                    <input type="text" id="srv-sub-url" placeholder="https://sub.example.com:2096/sub/" dir="ltr" class="text-sm font-mono !mt-2">
                    <p class="text-xs text-gray-500 mt-1">حتماً با http:// یا https:// شروع شود (مثال: https://domain.com/sub/)</p>
                </div>
            </div>
            
            <div class="flex flex-col sm:flex-row gap-4">
                <button onclick="saveServer()" class="w-full sm:flex-[2] btn-primary">ثبت اطلاعات</button>
                <button onclick="closeServerModal()" class="w-full sm:flex-[1] bg-[#27272a] hover:bg-[#3f3f46] text-white font-bold py-4 rounded-[18px] transition-colors text-lg">انصراف</button>
            </div>
        </div>
    </div>

    <script>
        function showToast(msg) {
            const toast = document.getElementById('toast');
            toast.textContent = msg; toast.classList.add('show');
            setTimeout(() => toast.classList.remove('show'), 3000);
        }
        async function api(path, options = {}) {
            const res = await fetch('/api' + path, { ...options, headers: { 'Content-Type': 'application/json' } });
            return await res.json();
        }
        window.onload = () => { if(localStorage.getItem('logged_in')) showApp(); };
        async function login() {
            const u = document.getElementById('username').value, p = document.getElementById('password').value;
            const res = await api('/login', { method: 'POST', body: JSON.stringify({username: u, password: p}) });
            if (res.success) { localStorage.setItem('logged_in', 'true'); showApp(); }
            else showToast("اطلاعات ورود اشتباه است");
        }
        function logout() { localStorage.clear(); location.reload(); }
        function showApp() {
            document.getElementById('login-screen').classList.add('hidden');
            document.getElementById('main-app').classList.remove('hidden');
            fetchServers();
        }

        async function fetchServers() {
            const servers = await api('/servers');
            window.serversData = servers;
            const list = document.getElementById('servers-list');
            if(servers.length === 0) {
                list.innerHTML = '<div class="text-center text-gray-500 py-10 font-bold">هیچ سروری ثبت نشده است.</div>';
                return;
            }
            list.innerHTML = servers.map(s => `
                <div class="bg-[#18181b] p-5 rounded-3xl flex flex-col md:flex-row gap-5 justify-between items-start md:items-center border border-[#3f3f46] hover:border-[#c084fc]/50 transition-colors w-full overflow-hidden">
                    <div class="flex items-center gap-4 w-full md:w-auto overflow-hidden">
                        <div class="min-w-[48px] h-12 rounded-2xl bg-[#c084fc]/10 flex items-center justify-center border border-[#c084fc]/20">
                            <i class="fas fa-network-wired text-[#c084fc] text-xl"></i>
                        </div>
                        <div class="overflow-hidden w-full">
                            <div class="font-black text-lg truncate flex items-center gap-2">
                                ${s.name || 'بدون نام'}
                                ${s.allow_sell ? '<i class="fas fa-cart-plus text-green-400 text-xs" title="فروش فعال"></i>' : ''}
                            </div>
                            <div class="text-xs text-gray-400 mt-1" dir="ltr">${s.host} <span class="text-[#c084fc] ml-2">(${s.panel_type === 'old' ? 'قدیمی' : 'جدید'})</span></div>
                        </div>
                    </div>
                    <div class="flex flex-wrap items-center gap-4 w-full md:w-auto justify-between md:justify-end mt-2 md:mt-0">
                        ${s.xray_config ? '<span class="bg-green-500/20 text-green-400 border border-green-500/30 px-3 py-2 rounded-xl text-xs font-bold flex items-center gap-2"><i class="fas fa-shield-check"></i> تونل فعال</span>' : '<span class="bg-gray-800 text-gray-300 px-3 py-2 rounded-xl text-xs font-bold">مستقیم</span>'}
                        <div class="flex gap-2 shrink-0">
                            <button onclick="editServer(${s.id})" class="w-12 h-12 rounded-xl bg-blue-500/10 text-blue-400 hover:bg-blue-500 hover:text-white transition-colors flex items-center justify-center"><i class="fas fa-pen"></i></button>
                            <button onclick="deleteServer(${s.id})" class="w-12 h-12 rounded-xl bg-red-500/10 text-red-500 hover:bg-red-500 hover:text-white transition-colors flex items-center justify-center"><i class="fas fa-trash"></i></button>
                        </div>
                    </div>
                </div>
            `).join('');
        }

        async function openLogsModal() {
            document.getElementById('logs-modal').classList.remove('hidden');
            await refreshLogs();
        }
        function closeLogsModal() { document.getElementById('logs-modal').classList.add('hidden'); }
        async function refreshLogs() {
            const consoleBox = document.getElementById('log-console');
            consoleBox.textContent = 'در حال بارگذاری لاگ‌ها...';
            try {
                const res = await api('/logs');
                consoleBox.textContent = res.logs || 'هیچ لاگی ثبت نشده است.';
                consoleBox.scrollTop = consoleBox.scrollHeight;
            } catch (e) {
                consoleBox.textContent = 'خطا در ارتباط و دریافت لاگ‌ها.';
            }
        }

        async function openSettingsModal() {
            const res = await api('/settings');
            document.getElementById('admin-ids-input').value = res.admin_ids || '';
            document.getElementById('iplimit-url-input').value = res.iplimit_url || '';
            document.getElementById('iplimit-token-input').value = res.iplimit_token || '';
            document.getElementById('settings-modal').classList.remove('hidden');
        }
        function closeSettingsModal() { document.getElementById('settings-modal').classList.add('hidden'); }
        async function saveSettings() {
            const admin_ids = document.getElementById('admin-ids-input').value;
            const iplimit_url = document.getElementById('iplimit-url-input').value.trim();
            const iplimit_token = document.getElementById('iplimit-token-input').value.trim();
            await api('/settings', {method: 'POST', body: JSON.stringify({admin_ids: admin_ids, iplimit_url: iplimit_url, iplimit_token: iplimit_token})});
            showToast("تنظیمات ذخیره شد");
            closeSettingsModal();
        }

        function toggleSubUrlField() {
            const allowSell = document.getElementById('srv-allow-sell').checked;
            const lbl = document.getElementById('srv-sub-label');
            if (lbl) {
                lbl.textContent = allowSell
                    ? 'آدرس پایه سابسکریپشن (الزامی برای فروش)'
                    : 'آدرس پایه سابسکریپشن (اختیاری - برای تعویض ساب)';
            }
        }

        function openServerModal(id = null) { 
            const title = document.getElementById('server-modal-title');
            if (id) {
                const s = window.serversData.find(x => x.id === id);
                document.getElementById('srv-id').value = s.id;
                document.getElementById('srv-name').value = s.name;
                document.getElementById('srv-host').value = s.host;
                document.getElementById('srv-user').value = s.user;
                document.getElementById('srv-pass').value = s.password;
                document.getElementById('srv-xray').value = s.xray_config;
                document.getElementById('srv-type').value = s.panel_type || 'new';
                document.getElementById('srv-allow-sell').checked = s.allow_sell ? true : false;
                document.getElementById('srv-sub-url').value = s.sub_url || '';
                title.innerHTML = '<i class="fas fa-pen ml-3"></i> ویرایش سرور';
            } else {
                document.getElementById('srv-id').value = '';
                document.getElementById('srv-name').value = '';
                document.getElementById('srv-host').value = '';
                document.getElementById('srv-user').value = '';
                document.getElementById('srv-pass').value = '';
                document.getElementById('srv-xray').value = '';
                document.getElementById('srv-type').value = 'new';
                document.getElementById('srv-allow-sell').checked = true;
                document.getElementById('srv-sub-url').value = '';
                title.innerHTML = '<i class="fas fa-server ml-3"></i> افزودن سرور جدید';
            }
            toggleSubUrlField();
            document.getElementById('server-modal').classList.remove('hidden'); 
        }
        function editServer(id) { openServerModal(id); }
        function closeServerModal() { document.getElementById('server-modal').classList.add('hidden'); }

        async function saveServer() {
            const id = document.getElementById('srv-id').value;
            const data = {
                name: document.getElementById('srv-name').value, host: document.getElementById('srv-host').value,
                user: document.getElementById('srv-user').value, password: document.getElementById('srv-pass').value,
                xray_config: document.getElementById('srv-xray').value, allow_sell: document.getElementById('srv-allow-sell').checked,
                panel_type: document.getElementById('srv-type').value,
                sub_url: document.getElementById('srv-sub-url').value.trim()
            };
            if(!data.host || !data.user || !data.password) return showToast("فیلدهای ضروری را پر کنید!");
            if(data.allow_sell && !(data.sub_url.startsWith('http://') || data.sub_url.startsWith('https://'))) {
                document.getElementById('srv-sub-url').focus();
                return showToast("برای فعال کردن فروش، وارد کردن آدرس معتبر سابسکریپشن (http/https) الزامی است!");
            }
            
            let res;
            if (id) {
                res = await api('/servers/'+id, {method: 'PUT', body: JSON.stringify(data)});
                if (res && res.success === false) return showToast(res.msg || 'خطا در ویرایش سرور');
                showToast('سرور با موفقیت ویرایش شد');
            } else {
                res = await api('/servers', {method: 'POST', body: JSON.stringify(data)});
                if (res && res.success === false) return showToast(res.msg || 'خطا در ثبت سرور');
                showToast('سرور جدید اضافه شد');
            }
            closeServerModal(); fetchServers(); 
        }
        async function deleteServer(id) {
            if(confirm('آیا از حذف این سرور اطمینان دارید؟')) { await api('/servers/'+id, {method:'DELETE'}); fetchServers(); }
        }
    </script>
</body>
</html>
EOF_HTML

# ==========================================
# 2. Xray Bot Script - Universal Adapter V2
# ==========================================
cat << 'EOF_BOT' > xray_bot.py
import telebot
from telebot import types, apihelper
import sqlite3, os, requests, json, urllib3, socket, subprocess, time, urllib.parse, uuid, random, string, re, base64
from concurrent.futures import ThreadPoolExecutor, as_completed
urllib3.disable_warnings()

try:
    conn = sqlite3.connect("/root/UserRenew/users.db")
    conn.execute("ALTER TABLE servers ADD COLUMN sub_url TEXT")
    conn.commit()
    conn.close()
except: pass

BOT_TOKEN = "BOT_TOKEN_PLACEHOLDER"
DB_PATH = "/root/UserRenew/users.db"

apihelper.CONNECT_TIMEOUT = 10
apihelper.READ_TIMEOUT = 25
bot = telebot.TeleBot(BOT_TOKEN, threaded=True, num_threads=8)
USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/115.0.0.0 Safari/537.36"

active_targets = {}
step_states = {}
create_states = {}

def safe_loads(val):
    if isinstance(val, (dict, list)): return val
    try: return json.loads(val) if val else {}
    except: return {}

def get_main_reply_keyboard():
    markup = types.ReplyKeyboardMarkup(resize_keyboard=True, row_width=2)
    markup.add("➕ ساخت کانفیگ جدید")
    markup.add("🔄 تمدید اکانت", "⏯ تغییر وضعیت (فعال/غیرفعال)")
    markup.add("🔄 استارت مجدد", "❌ حذف اکانت")
    return markup

def safe_delete_message(chat_id, message_id):
    try: bot.delete_message(chat_id, message_id)
    except: pass

def safe_answer_callback(call_id, text=None, show_alert=False):
    try: bot.answer_callback_query(call_id, text=text, show_alert=show_alert)
    except: pass

def safe_send(chat_id, text, reply_markup=None):
    if not text: return
    if reply_markup is None:
        reply_markup = get_main_reply_keyboard()
    try:
        bot.send_message(chat_id, text, parse_mode="Markdown", disable_web_page_preview=True, reply_markup=reply_markup)
    except:
        try:
            bot.send_message(chat_id, text, disable_web_page_preview=True, reply_markup=reply_markup)
        except Exception as e:
            print("Failed to send message:", e)

def get_session(base_url=None):
    s = requests.Session()
    s.verify = False
    s.headers.update({
        "User-Agent": USER_AGENT,
        "Accept": "application/json, text/plain, */*",
        "Content-Type": "application/json",
        "X-Requested-With": "XMLHttpRequest"
    })
    if base_url:
        parsed = urllib.parse.urlparse(base_url)
        s.headers.update({"Origin": f"{parsed.scheme}://{parsed.netloc}", "Referer": f"{base_url}/"})
    return s

def fetch_csrf_token(s, url, proxies=None):
    try:
        r = s.get(f"{url}/csrf-token", proxies=proxies, timeout=6)
        if r.status_code == 200:
            data = r.json()
            if data.get("success") and data.get("obj"):
                return str(data["obj"])
    except: pass
    if s.cookies.get("x-ui-csrf"):
        return s.cookies.get("x-ui-csrf")
    try:
        res_get = s.get(f"{url}/", proxies=proxies, timeout=6)
        match = re.search(r'name="csrf-token"\s+content="([^"]+)"', res_get.text, re.IGNORECASE)
        if match: return match.group(1)
    except: pass
    return None

def panel_login(s, url, username, password, proxies=None):
    try:
        pre_csrf = fetch_csrf_token(s, url, proxies)
        if pre_csrf: s.headers.update({"X-CSRF-Token": pre_csrf})
        s.headers.update({"Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"})
        res = s.post(f"{url}/login", data={"username": username, "password": password}, proxies=proxies, timeout=6)
        s.headers.update({"Content-Type": "application/json"})
        post_csrf = fetch_csrf_token(s, url, proxies)
        if post_csrf: s.headers.update({"X-CSRF-Token": post_csrf})
        elif s.cookies.get("x-ui-csrf"): s.headers.update({"X-CSRF-Token": s.cookies.get("x-ui-csrf")})
        return res
    except: return None

def get_db():
    conn = sqlite3.connect(DB_PATH, timeout=20)
    conn.row_factory = sqlite3.Row
    return conn

def get_admin_ids():
    conn = get_db(); c = conn.cursor()
    c.execute("SELECT value FROM settings WHERE key='admin_ids'")
    row = c.fetchone(); conn.close()
    if row and row['value']:
        ids = []
        for x in str(row['value']).split(','):
            try: ids.append(int(x.strip()))
            except: pass
        return ids
    return []

def get_iplimit_settings():
    conn = get_db(); c = conn.cursor()
    c.execute("SELECT key, value FROM settings WHERE key IN ('iplimit_url', 'iplimit_token')")
    rows = {r['key']: (r['value'] or '').strip() for r in c.fetchall()}
    conn.close()
    url = rows.get('iplimit_url') or os.environ.get('IPLIMIT_URL', '').strip()
    token = rows.get('iplimit_token') or os.environ.get('IPLIMIT_TOKEN', '').strip()
    return url, token

def get_free_port():
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(('', 0)); return s.getsockname()[1]

def build_xray_outbound(link):
    if not link: return None
    link = link.strip()
    proto = link.split("://")[0].lower()
    
    if proto == "vmess":
        try:
            b64_data = link.split("://")[1]
            pad = '=' * (-len(b64_data) % 4)
            v_data = json.loads(base64.b64decode(b64_data + pad).decode('utf-8'))
            outbound = {
                "protocol": "vmess",
                "settings": {"vnext": [{"address": v_data.get("add"), "port": int(v_data.get("port", 443)), "users": [{"id": v_data.get("id"), "alterId": int(v_data.get("aid", 0)), "security": "auto"}]}]},
                "streamSettings": {"network": v_data.get("net", "tcp"), "security": "tls" if v_data.get("tls") in ["tls", "1"] else "none"}
            }
            if v_data.get("net") == "ws": outbound["streamSettings"]["wsSettings"] = {"path": v_data.get("path", "/"), "headers": {"Host": v_data.get("host", "")}}
            elif v_data.get("net") == "grpc": outbound["streamSettings"]["grpcSettings"] = {"serviceName": v_data.get("path", "")}
            return outbound
        except Exception: return None

    elif proto == "vless":
        try:
            link = "vless://" + link.split("://")[-1]
            parsed = urllib.parse.urlparse(link)
            qs = urllib.parse.parse_qs(parsed.query, keep_blank_values=True)
            def get_qs(key, default=""): return qs.get(key, [""])[0] or default

            flow_val, sec_val, net_val, enc_val = get_qs("flow", ""), get_qs("security", "none"), get_qs("type", "tcp"), get_qs("encryption", "none")
            user_obj = {"id": parsed.username, "encryption": enc_val}
            if flow_val: user_obj["flow"] = flow_val

            outbound = {
                "protocol": "vless",
                "settings": {"vnext": [{"address": parsed.hostname, "port": int(parsed.port), "users": [user_obj]}]},
                "streamSettings": {"network": net_val, "security": sec_val}
            }

            if sec_val == "tls": outbound["streamSettings"]["tlsSettings"] = {"serverName": get_qs("sni", parsed.hostname), "fingerprint": get_qs("fp", "chrome")}
            elif sec_val == "reality": outbound["streamSettings"]["realitySettings"] = {"serverName": get_qs("sni", parsed.hostname), "fingerprint": get_qs("fp", "chrome"), "publicKey": get_qs("pbk", ""), "shortId": get_qs("sid", ""), "spiderX": get_qs("spx", "")}

            if net_val == "ws": outbound["streamSettings"]["wsSettings"] = {"path": get_qs("path", "/"), "headers": {"Host": get_qs("host", "")}}
            elif net_val == "grpc": outbound["streamSettings"]["grpcSettings"] = {"serviceName": get_qs("serviceName", "")}
            return outbound
        except Exception: return None
    return None

class XrayTunnel:
    def __init__(self, link):
        self.link = link
        self.p = None
        self.port = None
        self.cfg = None

    def __enter__(self):
        if not self.link or not (self.link.startswith("vless://") or self.link.startswith("vmess://")): return None
        out = build_xray_outbound(self.link)
        if not out: return None
        self.port = get_free_port()
        self.cfg = f'/tmp/userrenew_{self.port}.json'
        
        with open(self.cfg, 'w') as f:
            json.dump({"log": {"loglevel": "none"}, "inbounds": [{"port": self.port, "listen": "127.0.0.1", "protocol": "socks", "settings": {"udp": True, "auth": "noauth"}}], "outbounds": [out]}, f)
            
        self.p = subprocess.Popen(['/usr/local/bin/xray', 'run', '-c', self.cfg], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        
        connected = False
        for _ in range(30):
            try:
                with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
                    s.settimeout(0.1)
                    if s.connect_ex(('127.0.0.1', self.port)) == 0:
                        connected = True
                        break
            except: pass
            time.sleep(0.08)
            
        if not connected: time.sleep(0.5)
        return f"socks5h://127.0.0.1:{self.port}"

    def __exit__(self, *args):
        if self.p:
            try:
                self.p.terminate()
                self.p.wait(timeout=1.5)
            except Exception:
                try:
                    self.p.kill()
                    self.p.wait(timeout=1)
                except Exception: pass
        if self.cfg and os.path.exists(self.cfg):
            try: os.remove(self.cfg)
            except Exception: pass

def robust_client_action(s, url, action, inb_id, original_ib, client_dict, uuid_str, proxies):
    import urllib.parse
    import json
    base = url.rstrip('/')
    if s.cookies.get("x-ui-csrf"): s.headers.update({"X-CSRF-Token": s.cookies.get("x-ui-csrf")})
    
    email = client_dict.get("email", "") if client_dict else ""
    email_enc = urllib.parse.quote(str(email)) if email else ""
    uid = str(uuid_str or client_dict.get("id") or "")
    inb_id_int = int(inb_id) if str(inb_id).isdigit() else inb_id

    # ساخت کپی استاندارد با مقادیر امن عددی
    c = {}
    if client_dict:
        c = client_dict.copy()
        if uid and not c.get("id"): c["id"] = uid
        c["tgId"] = int(c.get("tgId") or 0)
        c["subId"] = str(c.get("subId") or "")
        c["limitIp"] = int(c.get("limitIp") or 0)
        c["totalGB"] = int(c.get("totalGB") or 0)
        c["expiryTime"] = int(c.get("expiryTime") or 0)
        c["reset"] = int(c.get("reset") or 0)
        c["enable"] = bool(c.get("enable", True))

    c_str = json.dumps({"clients": [c]})

    try:
        # ==========================================
        # 1. متد ساخت کاربر (ADD)
        # ==========================================
        if action == "add":
            # گام الف: نسخه 3.10 و جدید
            s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
            try:
                r = s.post(f"{base}/panel/api/clients/add", json={"inboundIds": [inb_id_int], "client": c}, proxies=proxies, timeout=6)
                if r.status_code == 200 and r.json().get("success"): return True
            except: pass

            # گام ب: نسخه‌های 3.0 تا 3.7 (Inbounds JSON)
            try:
                r = s.post(f"{base}/panel/api/inbounds/addClient", json={"id": inb_id_int, "settings": c_str}, proxies=proxies, timeout=6)
                if r.status_code == 200 and r.json().get("success"): return True
            except: pass

            # گام ج: نسخه‌های قدیمی (Form-Data)
            s.headers.update({"Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"})
            try:
                r = s.post(f"{base}/panel/api/inbounds/addClient", data={"id": inb_id_int, "settings": c_str}, proxies=proxies, timeout=6)
                if r.status_code == 200 and r.json().get("success"): return True
            except: pass

        # ==========================================
        # 2. متد تمدید و تغییر وضعیت (EXTEND / TOGGLE)
        # ==========================================
        elif action in ["extend", "toggle"]:
            # گام الف: استاندارد سنایی 3.10+ (بر پایه Email و بادی خالص)
            if email_enc:
                s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
                try:
                    r = s.post(f"{base}/panel/api/clients/update/{email_enc}", json=c, proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

            # گام ب: نسخه 3.7 و میانی (Clients update با UUID)
            if uid:
                s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
                try:
                    r = s.post(f"{base}/panel/api/clients/update/{uid}", json={"id": uid, "client": c}, proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

            # گام ج: نسخه 3 به پایین (Inbound updateClient بر پایه UUID با JSON)
            if uid:
                s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
                try:
                    r = s.post(f"{base}/panel/api/inbounds/updateClient/{uid}", json={"id": inb_id_int, "settings": c_str}, proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

            # گام د: نسخه کلاسیک x-ui (Form-Data)
            if uid:
                s.headers.update({"Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"})
                try:
                    r = s.post(f"{base}/panel/api/inbounds/updateClient/{uid}", data={"id": inb_id_int, "settings": c_str}, proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

        # ==========================================
        # 3. متد حذف کاربر (DELETE)
        # ==========================================
        elif action == "delete":
            # گام الف: بر پایه Email (نسخه‌های جدید)
            if email_enc:
                s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
                try:
                    r = s.post(f"{base}/panel/api/clients/{email_enc}/del", proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass
                try:
                    r = s.post(f"{base}/panel/api/clients/del/{email_enc}", proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

            # گام ب: بر پایه UUID در کلاینت‌ها (نسخه‌های میانی)
            if uid:
                s.headers.update({"Accept": "application/json", "Content-Type": "application/json"})
                try:
                    r = s.post(f"{base}/panel/api/clients/{uid}/del", proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

            # گام ج: نسخه‌های زیر 3 (delClient از اینباند)
            if uid:
                try:
                    r = s.post(f"{base}/panel/api/inbounds/{inb_id_int}/delClient/{uid}", proxies=proxies, timeout=6)
                    if r.status_code == 200 and r.json().get("success"): return True
                except: pass

    except Exception:
        pass

    return False

def reset_traffic_universal(session, base_url, inb_id, cl_email, cl_uuid, px):
    import urllib.parse
    email_raw = str(cl_email).strip()
    email_enc = urllib.parse.quote(email_raw) if email_raw else ""
    uid = str(cl_uuid).strip() if cl_uuid else ""
    inb_id_int = int(inb_id) if str(inb_id).isdigit() else inb_id

    session.headers.update({"Accept": "application/json, text/plain, */*", "Content-Type": "application/json"})
    
    endpoints = []
    if email_enc:
        endpoints.append(f"{base_url}/panel/api/clients/resetTraffic/{email_enc}")
        endpoints.append(f"{base_url}/panel/api/inbounds/{inb_id_int}/resetClientTraffic/{email_enc}")
    if uid:
        endpoints.append(f"{base_url}/panel/api/clients/resetTraffic/{uid}")
        endpoints.append(f"{base_url}/panel/api/inbounds/{inb_id_int}/resetClientTraffic/{uid}")

    for ep in endpoints:
        try:
            r = session.post(ep, proxies=px, timeout=5)
            if r.status_code == 200 and r.json().get("success", False):
                break
        except Exception:
            continue

def fetch_clients(server):
    url = server['host'].rstrip('/')
    if not url.startswith("http"): url = "https://" + url
    with XrayTunnel(server.get('xray_config', '')) as pxy:
        proxies = {"http": pxy, "https": pxy} if pxy else None
        s = get_session(url)
        try:
            res_login = panel_login(s, url, server['user'], server['password'], proxies)
            if not res_login: return []
            try: is_logged = res_login.json().get('success')
            except: is_logged = res_login.status_code == 200
            if not is_logged: return []
            
            res = s.get(f"{url}/panel/api/inbounds/list", proxies=proxies, timeout=8).json()
            clients_info = []
            for ib in res.get("obj", []):
                inbound_id = ib['id']
                settings = safe_loads(ib.get('settings', '{}'))
                stats = {st['email']: st for st in ib.get('clientStats', [])}
                for c in settings.get('clients', []):
                    em = c.get('email', '')
                    uid_str = c.get('id') or c.get('password') or ''
                    st = stats.get(em, {})
                    clients_info.append({
                        "server_id": server['id'], "server_name": server['name'] or url,
                        "inbound_id": inbound_id, "uuid": uid_str, "email": em, "enable": c.get('enable', True),
                        "total": st.get('total', 0), "up": st.get('up', 0), "down": st.get('down', 0), "expiry": st.get('expiryTime', 0),
                        "limit_ip": int(c.get('limitIp') or 0), "sub_id": str(c.get('subId') or '').strip()
                    })
            return clients_info
        except: return []

def perform_action(server_id, uuid_str, action, **kwargs):
    conn = get_db(); c = conn.cursor()
    c.execute("SELECT * FROM servers WHERE id=?", (server_id,))
    srv = c.fetchone(); conn.close()
    if not srv: return False, "سرور یافت نشد"

    srv = dict(srv)
    url = srv['host'].rstrip('/')
    if not url.startswith("http"): url = "https://" + url

    with XrayTunnel(srv.get('xray_config', '')) as pxy:
        proxies = {"http": pxy, "https": pxy} if pxy else None
        s = get_session(url)
        try:
            res_login = panel_login(s, url, srv['user'], srv['password'], proxies)
            if not res_login or res_login.status_code != 200: return False, f"خطا در ورود به پنل"
            
            inbounds = s.get(f"{url}/panel/api/inbounds/list", proxies=proxies, timeout=8).json().get("obj", [])
            
            targets = []
            for ib in inbounds:
                settings = safe_loads(ib.get('settings', '{}'))
                for cl in settings.get('clients', []):
                    c_id = cl.get('id') or cl.get('password') or ''
                    if c_id == uuid_str:
                        targets.append((ib, cl))
                        break
            
            if not targets: return False, "کلاینت در سرور یافت نشد"
            msg_out = ""
            new_enable_state = not targets[0][1].get('enable', True)
            
            for ib, cl in targets:
                target_inb = ib['id']
                
                if action == "delete":
                    robust_client_action(s, url, "delete", target_inb, ib, cl, uuid_str, proxies)
                    msg_out = "کانفیگ با موفقیت حذف شد. 🗑"

                elif action == "toggle":
                    cl['enable'] = new_enable_state
                    cl['tgId'] = 0
                    robust_client_action(s, url, "toggle", target_inb, ib, cl, uuid_str, proxies)
                    state_msg = "فعال ✅" if new_enable_state else "غیرفعال ⏸"
                    msg_out = f"وضعیت اکانت با موفقیت تغییر کرد و اکنون **{state_msg}** است."

                elif action == "limit_ip":
                    limit_ip = int(kwargs.get('limit_ip', 0))
                    cl['limitIp'] = limit_ip
                    cl['tgId'] = int(cl.get('tgId') or 0)
                    robust_client_action(s, url, "extend", target_inb, ib, cl, uuid_str, proxies)
                    lim_txt = "نامحدود ♾" if limit_ip == 0 else f"{limit_ip} کاربر"
                    msg_out = f"✅ **محدودیت آی‌پی اکانت به {lim_txt} تغییر یافت.** (حجم و زمان بدون تغییر)"

                elif action == "extend":
                    days, gb = kwargs['days'], kwargs['gb']
                    limit_ip = int(kwargs.get('limit_ip', 0))
                    exp_val = int(time.time() * 1000) + (days * 86400000) if days > 0 else 0
                    gb_val = int(gb * 1073741824) if gb > 0 else 0
                    
                    cl['enable'] = True
                    cl['expiryTime'] = exp_val
                    cl['totalGB'] = gb_val
                    cl['limitIp'] = limit_ip
                    cl['tgId'] = 0
                    
                    robust_client_action(s, url, "extend", target_inb, ib, cl, uuid_str, proxies)
                    reset_traffic_universal(s, url, target_inb, cl.get('email', ''), uuid_str, proxies)
                    msg_out = "✅ **اکانت با موفقیت تمدید و حجم آن ریست شد.**"
                    
            return True, msg_out
        except Exception as e: return False, f"خطا در پردازش تغییرات پنل: {str(e)}"

def resolve_sub_base_url(s, url, srv, proxies=None):
    sub_base_url = (srv.get('sub_url') or '').strip()
    if sub_base_url:
        return sub_base_url if sub_base_url.endswith('/') else sub_base_url + '/'
    try:
        r = s.post(f"{url}/panel/setting/all", proxies=proxies, timeout=6)
        if r.status_code == 404:
            r = s.get(f"{url}/panel/setting/all", proxies=proxies, timeout=6)
        if r.status_code == 200:
            obj = r.json().get("obj") or {}
            sub_uri = str(obj.get("subURI") or "").strip()
            if sub_uri and (sub_uri.startswith("http://") or sub_uri.startswith("https://")):
                return sub_uri if sub_uri.endswith('/') else sub_uri + '/'
            sub_domain = str(obj.get("subDomain") or "").strip() or urllib.parse.urlparse(url).hostname
            sub_port = str(obj.get("subPort") or "").strip()
            sub_path = str(obj.get("subPath") or "/sub/").strip() or "/sub/"
            if not sub_path.startswith('/'): sub_path = '/' + sub_path
            if not sub_path.endswith('/'): sub_path = sub_path + '/'
            has_tls = bool(str(obj.get("subCertFile") or "").strip()) or str(sub_port) == "443"
            scheme = "https" if has_tls else "http"
            port_str = "" if sub_port in ["", "80", "443"] else f":{sub_port}"
            if sub_domain:
                return f"{scheme}://{sub_domain}{port_str}{sub_path}"
    except Exception:
        pass
    return ""

def rotate_client_credentials(server_id, old_uuid):
    conn = get_db(); c = conn.cursor()
    c.execute("SELECT * FROM servers WHERE id=?", (server_id,))
    srv = c.fetchone(); conn.close()
    if not srv: return False, "سرور یافت نشد", None
    srv = dict(srv)

    url = srv['host'].rstrip('/')
    if not url.startswith("http"): url = "https://" + url
    sub_base_url = srv.get('sub_url', '').strip() if srv.get('sub_url') else ''
    parsed_url = urllib.parse.urlparse(url)

    with XrayTunnel(srv.get('xray_config', '')) as pxy:
        proxies = {"http": pxy, "https": pxy} if pxy else None
        s = get_session(url)
        try:
            res_login = panel_login(s, url, srv['user'], srv['password'], proxies)
            if not res_login or res_login.status_code != 200: return False, "خطا در ورود به پنل", None

            inbounds_data = s.get(f"{url}/panel/api/inbounds/list", proxies=proxies, timeout=8).json().get("obj", [])
            targets = []
            for ib in inbounds_data:
                settings = safe_loads(ib.get('settings', '{}'))
                for cl in settings.get('clients', []):
                    c_id = cl.get('id') or cl.get('password') or ''
                    if c_id == old_uuid:
                        targets.append((ib, cl))
                        break

            if not targets: return False, "کلاینت در سرور یافت نشد", None

            username = targets[0][1].get('email', '')
            new_uid = str(uuid.uuid4())
            new_subid = ''.join(random.choices(string.ascii_lowercase + string.digits, k=16))
            effective_new_id = new_uid
            updated_count = 0

            for ib, cl in targets:
                proto = ib.get('protocol', 'vless')
                cl_upd = cl.copy()
                cl_upd['subId'] = new_subid
                cl_upd['tgId'] = int(cl_upd.get('tgId') or 0)
                if proto in ["trojan", "shadowsocks"] or ('password' in cl_upd and 'id' not in cl_upd):
                    cl_upd['password'] = new_uid.replace("-", "")[:16]
                    effective_new_id = cl_upd['password']
                else:
                    cl_upd['id'] = new_uid
                    effective_new_id = new_uid

                if robust_client_action(s, url, "extend", ib['id'], ib, cl_upd, old_uuid, proxies):
                    updated_count += 1

            if updated_count == 0:
                return False, "❌ خطا در بروزرسانی UUID و لینک ساب در پنل", None

            raw_configs = []
            final_sub_url = ""
            sub_base_url = resolve_sub_base_url(s, url, srv, proxies)
            if sub_base_url:
                final_sub_url = f"{sub_base_url}{new_subid}"
                time.sleep(1.0)
                for _ in range(4):
                    try:
                        r_sub = requests.get(final_sub_url, headers={"User-Agent": USER_AGENT}, verify=False, proxies=proxies, timeout=4)
                        if r_sub.status_code == 200:
                            text = r_sub.text.strip()
                            try:
                                pad = '=' * (-len(text) % 4)
                                decoded = base64.b64decode(text + pad).decode('utf-8')
                                lines = decoded.split('\n')
                            except: lines = text.split('\n')
                            for line in lines:
                                if "://" in line.strip(): raw_configs.append(f"`{line.strip()}`")
                            if raw_configs: break
                    except: pass
                    time.sleep(0.3)

            if not raw_configs:
                for ib, _ in targets:
                    try:
                        stream_settings = safe_loads(ib.get('streamSettings', '{}'))
                        conn_address = ib.get('listen', '')
                        if not conn_address or conn_address in ['0.0.0.0', '::']:
                            try: conn_address = urllib.parse.urlparse(sub_base_url).hostname if sub_base_url else parsed_url.hostname
                            except: conn_address = parsed_url.hostname
                        conn_port = ib['port']
                        ext_proxies = stream_settings.get("externalProxy", [])
                        if ext_proxies and isinstance(ext_proxies, list) and len(ext_proxies) > 0:
                            ep = ext_proxies[0]
                            if ep.get("dest"): conn_address = ep.get("dest")
                            if ep.get("port"): conn_port = ep.get("port")
                        inb_remark = ib.get('remark', '').strip()
                        final_remark = f"{inb_remark} -{username}" if inb_remark else username
                        cfg = generate_raw_config_exact(ib.get('protocol', 'vless'), new_uid, conn_address, conn_port, stream_settings, final_remark)
                        if cfg: raw_configs.append(cfg)
                    except: pass

            msg1 = (
                "✅ **UUID و لینک سابسکریپشن با موفقیت تعویض شد!**\n\n"
                f"👤 نام:\n`{username}`\n"
                f"🔑 UUID جدید:\n`{effective_new_id}`\n"
                f"🔗 تعداد کانفیگ های بروزرسانی شده: {updated_count} عدد\n"
                "ℹ️ حجم، مصرف و زمان اعتبار اکانت بدون تغییر باقی ماند."
            )
            msg2 = f"🌐 لینک سابسکریپشن:(بدون vpn باز شود)\n{final_sub_url}" if final_sub_url else ""
            msg3 = "📄 کانفیگ های جدید شما:\n\n" + "\n\n".join(raw_configs) if raw_configs else ""
            return True, (msg1, msg2, msg3), effective_new_id
        except Exception as e:
            return False, f"خطا در تعویض اطلاعات: {str(e)}", None

def generate_raw_config_exact(protocol, uid, address, port, stream_settings, remark):
    net = stream_settings.get("network", "tcp")
    sec = stream_settings.get("security", "none")
    q = {"type": net}
    if protocol == "vless": q["encryption"] = "none"
    q["security"] = sec
    
    sni_val = ""
    if sec == "tls": sni_val = stream_settings.get("tlsSettings", {}).get("serverName", "")
    elif sec == "reality": sni_val = stream_settings.get("realitySettings", {}).get("serverName", "")
        
    if net == "ws":
        ws = stream_settings.get("wsSettings", {})
        if ws.get("path"): q["path"] = ws.get("path")
        headers = ws.get("headers", {})
        host_val = headers.get("Host") or headers.get("host")
        if host_val: q["host"] = host_val
        elif sni_val: q["host"] = sni_val
    elif net == "grpc":
        grpc = stream_settings.get("grpcSettings", {})
        if grpc.get("serviceName"): q["serviceName"] = grpc.get("serviceName")
        if grpc.get("multiMode"): q["mode"] = "multi"
    elif net == "tcp":
        tcp = stream_settings.get("tcpSettings", {})
        if tcp.get("header", {}).get("type") == "http":
            q["headerType"] = "http"
            hosts = tcp.get("header", {}).get("request", {}).get("headers", {}).get("Host", [])
            if hosts: q["host"] = hosts[0] if isinstance(hosts, list) else hosts

    if sec == "tls":
        tls = stream_settings.get("tlsSettings", {})
        if tls.get("serverName"): q["sni"] = tls.get("serverName")
        if tls.get("settings", {}).get("fingerprint"): q["fp"] = tls.get("settings", {}).get("fingerprint")
        if tls.get("alpn"):
            alpn = tls.get("alpn")
            q["alpn"] = ",".join(alpn) if isinstance(alpn, list) else alpn
    elif sec == "reality":
        reality = stream_settings.get("realitySettings", {})
        if reality.get("serverName"): q["sni"] = reality.get("serverName")
        if reality.get("settings", {}).get("fingerprint"): q["fp"] = reality.get("settings", {}).get("fingerprint")
        if reality.get("settings", {}).get("publicKey"): q["pbk"] = reality.get("settings", {}).get("publicKey")
        shortIds = reality.get("settings", {}).get("shortIds", [])
        if shortIds and len(shortIds) > 0: q["sid"] = shortIds[0]
        if reality.get("alpn"):
            alpn = reality.get("alpn")
            q["alpn"] = ",".join(alpn) if isinstance(alpn, list) else alpn

    order = ["encryption", "security", "type", "path", "host", "fp", "alpn", "sni", "pbk", "sid"]
    ordered_q = {k: q[k] for k in order if k in q}
    for k in q:
        if k not in ordered_q: ordered_q[k] = q[k]

    q_str = "&".join(f"{k}={urllib.parse.quote(str(v), safe='')}" for k, v in ordered_q.items() if v)
    remark_encoded = urllib.parse.quote(remark, safe='')
    
    if protocol == "vless": link = f"vless://{uid}@{address}:{port}?{q_str}#{remark_encoded}"
    elif protocol == "trojan":
        t_pass = uid.replace("-", "")[:16]
        link = f"trojan://{t_pass}@{address}:{port}?{q_str}#{remark_encoded}"
    else: return ""
    return f"`{link}`"

def create_config(server_id, inb_ids_list, username, days, gb, limit_ip=0):
    conn = get_db(); c = conn.cursor()
    c.execute("SELECT * FROM servers WHERE id=?", (server_id,))
    srv = c.fetchone(); conn.close()
    if not srv: return False, "سرور یافت نشد", None
    srv = dict(srv)

    url = srv['host'].rstrip('/')
    if not url.startswith("http"): url = "https://" + url
    sub_base_url = srv.get('sub_url', '').strip() if srv.get('sub_url') else ''
    parsed_url = urllib.parse.urlparse(url)
    
    with XrayTunnel(srv.get('xray_config', '')) as pxy:
        proxies = {"http": pxy, "https": pxy} if pxy else None
        s = get_session(url)
        try:
            res_login = panel_login(s, url, srv['user'], srv['password'], proxies)
            if not res_login or res_login.status_code != 200: return False, "خطا در ورود به پنل", None
            
            inbounds_data = s.get(f"{url}/panel/api/inbounds/list", proxies=proxies, timeout=8).json().get("obj", [])
            
            for ib in inbounds_data:
                settings = safe_loads(ib.get('settings', '{}'))
                for cl in settings.get('clients', []):
                    if cl.get('email', '').lower() == username.lower():
                        return False, "⚠️ **خطا:** کاربری با این نام از قبل وجود دارد! لطفاً نام دیگری انتخاب کنید.", None
            
            uid = str(uuid.uuid4())
            subid = ''.join(random.choices(string.ascii_lowercase + string.digits, k=16))
            created_count = 0
            
            for inb_id in inb_ids_list:
                target_ib = next((x for x in inbounds_data if x['id'] == inb_id), None)
                protocol = target_ib['protocol'] if target_ib else 'vless'
                
                client_dict = {
                    "email": username, "enable": True,
                    "expiryTime": int(time.time() * 1000) + (days * 86400000) if days > 0 else 0,
                    "totalGB": int(gb * 1073741824) if gb > 0 else 0,
                    "subId": subid, "tgId": 0, "limitIp": int(limit_ip), "reset": 0
                }
                
                if protocol in ["vless", "vmess"]:
                    client_dict["id"] = uid
                    if protocol == "vless" and "ws" not in str(target_ib.get("streamSettings", "")):
                        client_dict["flow"] = ""
                elif protocol in ["trojan", "shadowsocks"]: client_dict["password"] = uid.replace("-", "")[:16]
                
                if robust_client_action(s, url, "add", inb_id, target_ib, client_dict, uid, proxies):
                    created_count += 1
            
            if created_count > 0:
                raw_configs = []
                final_sub_url = ""
                sub_base_url = resolve_sub_base_url(s, url, srv, proxies)
                
                if sub_base_url:
                    final_sub_url = f"{sub_base_url}{subid}"
                    
                    time.sleep(1.2)
                    for _ in range(4):
                        try:
                            r_sub = requests.get(final_sub_url, headers={"User-Agent": USER_AGENT}, verify=False, proxies=proxies, timeout=4)
                            if r_sub.status_code == 200:
                                text = r_sub.text.strip()
                                try:
                                    pad = '=' * (-len(text) % 4)
                                    decoded = base64.b64decode(text + pad).decode('utf-8')
                                    lines = decoded.split('\n')
                                except: lines = text.split('\n')
                                for line in lines:
                                    if "://" in line.strip(): raw_configs.append(f"`{line.strip()}`")
                                if raw_configs: break
                        except: pass
                        time.sleep(0.3)

                if not raw_configs:
                    for inb_id in inb_ids_list:
                        target_ib = next((x for x in inbounds_data if x['id'] == inb_id), None)
                        if not target_ib: continue
                        try:
                            stream_settings = safe_loads(target_ib.get('streamSettings', '{}'))
                            conn_address = target_ib.get('listen', '')
                            if not conn_address or conn_address in ['0.0.0.0', '::']:
                                try: conn_address = urllib.parse.urlparse(sub_base_url).hostname if sub_base_url else parsed_url.hostname
                                except: conn_address = parsed_url.hostname
                            conn_port = target_ib['port']
                            ext_proxies = stream_settings.get("externalProxy", [])
                            if ext_proxies and isinstance(ext_proxies, list) and len(ext_proxies) > 0:
                                ep = ext_proxies[0]
                                if ep.get("dest"): conn_address = ep.get("dest")
                                if ep.get("port"): conn_port = ep.get("port")
                            inb_remark = target_ib.get('remark', '').strip()
                            final_remark = f"{inb_remark} -{username}" if inb_remark else username
                            cfg = generate_raw_config_exact(target_ib.get('protocol', 'vless'), uid, conn_address, conn_port, stream_settings, final_remark)
                            if cfg: raw_configs.append(cfg)
                        except: pass
                
                gb_str = 'نامحدود' if gb==0 else f"{gb} GB"
                days_str = 'نامحدود' if days==0 else f"{days} روز"
                limit_ip_str = 'نامحدود' if int(limit_ip)==0 else f"{int(limit_ip)} کاربر"
                
                msg1 = (
                    "✅ اکانت شخصی خریداری شده تقدیم به شما\n\n"
                    f"👤 نام:\n`{username}`\n"
                    f"🔑 کد UUID:\n`{uid}`\n"
                    f"📦 حجم: {gb_str}\n"
                    f"⏳ اعتبار: {days_str}\n"
                    f"📱 محدودیت آی‌پی ( تعداد کاربر ) برای کل کانفیگ ها : {limit_ip_str}\n"
                    f"🔗 تعداد کانفیگ های فعال ( تانل ) : {created_count} عدد\n"
                    "📎 برای استعلام حجم و زمان کانفیگ و دریافت کانفیگ جدید در صورت نیاز از همان لینک ساب استفاده کنید."
                )
                
                msg2 = ""
                if final_sub_url: msg2 = f"🌐 لینک سابسکریپشن:(بدون vpn باز شود)\n{final_sub_url}"
                    
                msg3 = ""
                if raw_configs: msg3 = "📄 کانفیگ های شخصی شما:\n\n" + "\n\n".join(raw_configs)
                else: msg3 = "⚠️ *ربات نتوانست کانفیگ‌ها را از لینک ساب استخراج کند. لطفاً دستور /set\\_sub را بررسی کنید.*"
                    
                return True, (msg1, msg2, msg3), uid
                
            return False, "خطا در ساخت اکانت توسط پنل", None
        except Exception as e: return False, f"خطای ارتباط: {str(e)}", None

def check_admin(m):
    admin_ids = get_admin_ids()
    if not admin_ids or m.chat.id not in admin_ids:
        safe_send(m.chat.id, f"🔒 **دسترسی غیرمجاز!**\n\nآیدی عددی تلگرام شما:\n`{m.chat.id}`", reply_markup=types.ReplyKeyboardRemove())
        return False
    return True

@bot.message_handler(commands=['start'])
def start(m):
    if not check_admin(m): return
    active_targets.pop(m.chat.id, None)
    step_states.pop(m.chat.id, None)
    create_states.pop(m.chat.id, None)
    bot.clear_step_handler_by_chat_id(m.chat.id)
    text = "به دستیار هوشمند CRM خوش آمدید! 🤖\n\nبرای جستجو و مدیریت، کانفیگ، لینک سابسکریپشن، یوزرنیم یا UUID را بفرستید."
    safe_send(m.chat.id, text, reply_markup=get_main_reply_keyboard())

@bot.message_handler(commands=['set_sub'])
def set_sub_command(m):
    if not check_admin(m): return
    conn = get_db(); servers = conn.execute("SELECT * FROM servers").fetchall(); conn.close()
    if not servers: return safe_send(m.chat.id, "❌ سروری یافت نشد.", reply_markup=get_main_reply_keyboard())
    markup = types.InlineKeyboardMarkup(row_width=1)
    for s in servers: markup.add(types.InlineKeyboardButton(f"🌐 {s['name']}", callback_data=f"setsub_{s['id']}"))
    safe_send(m.chat.id, "برای اینکه ربات کانفیگ‌ها رو دقیقاً مثل پنل تولید کنه، سرور مورد نظر رو انتخاب کنید:", reply_markup=markup)

@bot.callback_query_handler(func=lambda c: c.data.startswith('setsub_'))
def handle_setsub_ask(call):
    try:
        safe_answer_callback(call.id)
        sid = int(call.data.split('_')[1])
        safe_delete_message(call.message.chat.id, call.message.message_id)
        msg = bot.send_message(call.message.chat.id, "🔗 **آدرس پایه سابسکریپشن این سرور رو وارد کنید:**\n\nمثال: `https://172.235.163.80:2096/sub/`\n\nبرای انصراف بنویسید: لغو", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, lambda m: handle_setsub_save(m, sid))
    except Exception as e:
        print("handle_setsub_ask error:", e)
        safe_send(call.message.chat.id, "❌ خطایی رخ داد. دوباره تلاش کنید.", reply_markup=get_main_reply_keyboard())

def handle_setsub_save(m, sid):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ لطفاً لینک را بصورت متن وارد کنید (یا بنویسید: لغو):", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, lambda msg2: handle_setsub_save(msg2, sid))
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.startswith("http"):
            return safe_send(m.chat.id, "آدرس نامعتبر است. حتماً باید با http یا https شروع شود.", reply_markup=get_main_reply_keyboard())
        conn = sqlite3.connect(DB_PATH)
        conn.execute("UPDATE servers SET sub_url=? WHERE id=?", (txt, sid))
        conn.commit(); conn.close()
        safe_send(m.chat.id, "✅ **لینک ساب ثبت شد!**\nربات از این به بعد خروجی ۱۰۰٪ دقیق را از این مسیر استخراج می‌کند.", reply_markup=get_main_reply_keyboard())
    except Exception as e:
        print("handle_setsub_save error:", e)
        bot.clear_step_handler_by_chat_id(m.chat.id)
        safe_send(m.chat.id, "❌ خطایی در ثبت لینک رخ داد.", reply_markup=get_main_reply_keyboard())

def get_inb_keyboard(chat_id):
    st = create_states.get(chat_id)
    markup = types.InlineKeyboardMarkup(row_width=1)
    if not st: return markup
    for ib in st.get('inbounds', []):
        mark = "✅ " if ib['id'] in st['selected'] else "▫️ "
        markup.add(types.InlineKeyboardButton(f"{mark}پورت: {ib['port']} ({ib.get('protocol','-')}) | {ib.get('remark','-')}", callback_data=f"cr_inb_{ib['id']}"))
    
    row = []
    row.append(types.InlineKeyboardButton("☑️ انتخاب همه", callback_data="cr_all"))
    row.append(types.InlineKeyboardButton("📥 تایید", callback_data="cr_done"))
    markup.add(*row)
    markup.add(types.InlineKeyboardButton("❌ انصراف", callback_data="cr_cancel"))
    return markup

@bot.message_handler(func=lambda m: True)
def handle_messages(m):
    try:
        if not check_admin(m): return
        if not m.text:
            return safe_send(m.chat.id, "⚠️ لطفاً متن، کانفیگ، یوزرنیم یا UUID ارسال کنید.", reply_markup=get_main_reply_keyboard())
        txt = m.text.strip()
        
        if txt == "🔄 استارت مجدد" or txt == "لغو" or txt == "/start":
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)

        if txt == "➕ ساخت کانفیگ جدید":
            conn = get_db(); servers = conn.execute("SELECT * FROM servers WHERE allow_sell=1").fetchall(); conn.close()
            if not servers: return safe_send(m.chat.id, "❌ هیچ سروری برای فروش فعال نیست!", reply_markup=get_main_reply_keyboard())
            markup = types.InlineKeyboardMarkup(row_width=1)
            for s in servers: markup.add(types.InlineKeyboardButton(f"🌐 {s['name']}", callback_data=f"cr_srv_{s['id']}"))
            safe_send(m.chat.id, "سرور مورد نظر را انتخاب کنید:", reply_markup=markup)
            return

        if txt in ["🔄 تمدید اکانت", "⏯ تغییر وضعیت (فعال/غیرفعال)", "❌ حذف اکانت"]:
            target = active_targets.get(m.chat.id)
            if not target: return safe_send(m.chat.id, "⚠️ هیچ اکانتی انتخاب نشده است! ابتدا جستجو کنید.", reply_markup=get_main_reply_keyboard())
            if txt == "❌ حذف اکانت":
                wait = bot.send_message(m.chat.id, "⏳ در حال حذف...", reply_markup=get_main_reply_keyboard())
                ok, msg = perform_action(target['sid'], target['uuid'], "delete")
                safe_delete_message(m.chat.id, wait.message_id)
                safe_send(m.chat.id, msg, reply_markup=get_main_reply_keyboard())
                active_targets.pop(m.chat.id, None)
            elif txt == "⏯ تغییر وضعیت (فعال/غیرفعال)":
                wait = bot.send_message(m.chat.id, "⏳ در حال تغییر وضعیت...", reply_markup=get_main_reply_keyboard())
                ok, msg = perform_action(target['sid'], target['uuid'], "toggle")
                safe_delete_message(m.chat.id, wait.message_id)
                safe_send(m.chat.id, msg, reply_markup=get_main_reply_keyboard())
                if ok:
                    conn = get_db(); srv = conn.execute('SELECT * FROM servers WHERE id=?', (target['sid'],)).fetchone(); conn.close()
                    if srv:
                        for cl in fetch_clients(dict(srv)):
                            if cl['uuid'] == target['uuid']:
                                show_client_info_and_keyboard(m.chat.id, cl)
                                break
            elif txt == "🔄 تمدید اکانت":
                step_states[m.chat.id] = {'sid': target['sid'], 'uuid': target['uuid']}
                msg = bot.send_message(m.chat.id, "🔄 **تمدید:**\nتعداد روز را بصورت عدد وارد کنید:\n(0 = نامحدود | لغو)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
                bot.register_next_step_handler(msg, step_days)
            return

        bot.clear_step_handler_by_chat_id(m.chat.id)
        query = txt
        if "vless://" in txt.lower():
            m_v = re.search(r'vless://[^\s]+', txt, re.IGNORECASE)
            if m_v: query = urllib.parse.urlparse(m_v.group(0)).username or txt
        elif "trojan://" in txt.lower():
            m_t = re.search(r'trojan://[^\s]+', txt, re.IGNORECASE)
            if m_t: query = urllib.parse.urlparse(m_t.group(0)).username or txt
        elif "http://" in txt.lower() or "https://" in txt.lower():
            m_u = re.search(r'https?://[^\s]+', txt, re.IGNORECASE)
            if m_u:
                path_parts = [p for p in urllib.parse.urlparse(m_u.group(0)).path.split('/') if p]
                if path_parts: query = path_parts[-1]
        msg_wait = bot.reply_to(m, "⏳ در حال جستجو...")
        conn = get_db(); servers = conn.execute("SELECT * FROM servers").fetchall(); conn.close()
        
        unique_found = {}
        server_list = [dict(s) for s in servers]
        
        if server_list:
            max_th = min(len(server_list), 6)
            with ThreadPoolExecutor(max_workers=max_th) as executor:
                futures = [executor.submit(fetch_clients, srv) for srv in server_list]
                for fut in as_completed(futures, timeout=25):
                    try:
                        clients_group = fut.result(timeout=2)
                        for cl in clients_group:
                            cl_sub = str(cl.get('sub_id') or '').strip()
                            if query == cl['uuid'] or query.lower() == cl['email'].lower() or (cl_sub and query.lower() == cl_sub.lower()):
                                key = f"{cl['server_id']}_{cl['uuid']}"
                                if key not in unique_found: unique_found[key] = cl
                    except Exception:
                        pass
        
        found = list(unique_found.values())
        safe_delete_message(m.chat.id, msg_wait.message_id)
        if not found: return safe_send(m.chat.id, "❌ اکانتی یافت نشد!", reply_markup=get_main_reply_keyboard())
        if len(found) > 1:
            markup = types.InlineKeyboardMarkup(row_width=1)
            for cl in found: markup.add(types.InlineKeyboardButton(f"سـرور: {cl['server_name']} | یوزر: {cl['email']}", callback_data=f"sel_{cl['server_id']}_{cl['uuid']}"))
            safe_send(m.chat.id, "⚠️ **تکرار در چند سرور!** انتخاب کنید:", reply_markup=markup)
        else: show_client_info_and_keyboard(m.chat.id, found[0])
    except Exception as e:
        print("handle_messages error:", e)
        bot.clear_step_handler_by_chat_id(m.chat.id)
        safe_send(m.chat.id, "❌ خطایی در پردازش رخ داد. منو بازگردانی شد.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data.startswith('sel_'))
def handle_select_client(call):
    try:
        safe_answer_callback(call.id)
        parts = call.data.split('_', 2)
        if len(parts) < 3: return
        sid, uid = int(parts[1]), parts[2]
        safe_delete_message(call.message.chat.id, call.message.message_id)
        conn = get_db(); srv = conn.execute("SELECT * FROM servers WHERE id=?", (sid,)).fetchone(); conn.close()
        if not srv:
            return safe_send(call.message.chat.id, "❌ سرور یافت نشد.", reply_markup=get_main_reply_keyboard())
        for cl in fetch_clients(dict(srv)):
            if cl['uuid'] == uid:
                show_client_info_and_keyboard(call.message.chat.id, cl)
                return
        safe_send(call.message.chat.id, "❌ اکانت در این سرور یافت نشد.", reply_markup=get_main_reply_keyboard())
    except Exception as e:
        print("handle_select_client error:", e)
        safe_send(call.message.chat.id, "❌ خطا در انتخاب اکانت.", reply_markup=get_main_reply_keyboard())

def show_client_info_and_keyboard(chat_id, cl):
    active_targets[chat_id] = {'sid': cl['server_id'], 'uuid': cl['uuid'], 'email': cl['email']}
    status = "✅ فعال" if cl['enable'] else "⏸ غیرفعال"
    used = (cl['up'] + cl['down']) / (1024**3)
    total = cl['total'] / (1024**3) if cl['total'] > 0 else 0
    t_left = (cl['expiry'] - (time.time() * 1000)) / (24*3600*1000)
    exp_str = f"{t_left:.1f} روز" if cl['expiry'] > 0 and t_left > 0 else "❌ پایان یافته" if cl['expiry'] > 0 else "♾ نامحدود"
    markup = types.InlineKeyboardMarkup(row_width=2)
    markup.add(types.InlineKeyboardButton(f"👤 {cl['email']}", callback_data="ign"), types.InlineKeyboardButton(f"🖥 {cl['server_name']}", callback_data="ign"))
    markup.add(types.InlineKeyboardButton(f"📦 {'♾' if total==0 else f'{total:.1f} GB'}", callback_data="ign"), types.InlineKeyboardButton(f"📉 مصرف: {used:.2f} GB", callback_data="ign"))
    limit_ip = int(cl.get('limit_ip') or 0)
    limit_str = "♾ نامحدود" if limit_ip == 0 else f"{limit_ip} کاربر"
    markup.add(types.InlineKeyboardButton(f"⏳ {exp_str}", callback_data="ign"), types.InlineKeyboardButton(f"وضعیت: {status}", callback_data="ign"))
    markup.add(types.InlineKeyboardButton(f"📱 محدودیت آی‌پی: {limit_str} ✏️", callback_data=f"editip_{cl['server_id']}_{cl['uuid']}"))
    markup.add(types.InlineKeyboardButton("🔑 تعویض UUID و لینک ساب", callback_data=f"rotask_{cl['server_id']}_{cl['uuid']}"))
    markup.add(types.InlineKeyboardButton("🛡 معافیت تست ۱۰ دقیقه", callback_data=f"exempt10_{cl['server_id']}_{cl['uuid']}"))
    safe_send(chat_id, "🔍 **اکانت پیدا شد!**", reply_markup=get_main_reply_keyboard())
    safe_send(chat_id, "📊 **جزئیات:**", reply_markup=markup)

@bot.callback_query_handler(func=lambda c: c.data.startswith('editip_'))
def handle_edit_limit_ip_start(call):
    try:
        cid = call.message.chat.id
        if cid not in get_admin_ids():
            return safe_answer_callback(call.id, "🔒 دسترسی غیرمجاز!", show_alert=True)
        safe_answer_callback(call.id)
        parts = call.data.split('_', 2)
        if len(parts) < 3: return
        sid, uid = int(parts[1]), parts[2]
        step_states[cid] = {'sid': sid, 'uuid': uid}
        msg = bot.send_message(
            cid,
            "📱 **تغییر محدودیت آی‌پی (تعداد کاربر):**\nعدد جدید را وارد کنید (حجم و زمان تغییری نمی‌کند):\n(0 = نامحدود | لغو)",
            parse_mode="Markdown",
            reply_markup=types.ReplyKeyboardRemove()
        )
        bot.register_next_step_handler(msg, step_edit_limit_ip)
    except Exception as e:
        print("handle_edit_limit_ip_start error:", e)
        safe_send(call.message.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def step_edit_limit_ip(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد!\nتعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_edit_limit_ip)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد!\nتعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_edit_limit_ip)
            return
        st = step_states.get(m.chat.id)
        if not st:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره اکانت را انتخاب کنید.", reply_markup=get_main_reply_keyboard())
        wait = bot.send_message(m.chat.id, "⏳ در حال تغییر محدودیت آی‌پی...", reply_markup=types.ReplyKeyboardRemove())
        ok, msg_resp = perform_action(st['sid'], st['uuid'], "limit_ip", limit_ip=int(txt))
        safe_delete_message(m.chat.id, wait.message_id)
        safe_send(m.chat.id, msg_resp, reply_markup=get_main_reply_keyboard())
        if ok:
            conn = get_db(); srv = conn.execute('SELECT * FROM servers WHERE id=?', (st['sid'],)).fetchone(); conn.close()
            if srv:
                for cl in fetch_clients(dict(srv)):
                    if cl['uuid'] == st['uuid']:
                        show_client_info_and_keyboard(m.chat.id, cl)
                        break
        step_states.pop(m.chat.id, None)
    except Exception as e:
        print("step_edit_limit_ip error:", e)
        step_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی در تغییر محدودیت آی‌پی رخ داد.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data.startswith('rotask_'))
def handle_rotate_ask(call):
    try:
        cid = call.message.chat.id
        if cid not in get_admin_ids():
            return safe_answer_callback(call.id, "🔒 دسترسی غیرمجاز!", show_alert=True)
        safe_answer_callback(call.id)
        parts = call.data.split('_', 2)
        if len(parts) < 3: return
        sid, uid = int(parts[1]), parts[2]
        markup = types.InlineKeyboardMarkup(row_width=2)
        markup.add(
            types.InlineKeyboardButton("✅ بله، تعویض شود", callback_data=f"rotok_{sid}_{uid}"),
            types.InlineKeyboardButton("❌ انصراف", callback_data="rotno")
        )
        safe_send(
            cid,
            "⚠️ **تایید تعویض UUID و لینک ساب**\n\nبا این کار UUID و لینک سابسکریپشن جدید ساخته شده و لینک/کانفیگ قبلی از کار می‌افتد (حجم و زمان بدون تغییر می‌ماند).\n\nآیا مطمئن هستید؟",
            reply_markup=markup
        )
    except Exception as e:
        print("handle_rotate_ask error:", e)
        safe_send(call.message.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data == "rotno")
def handle_rotate_cancel(call):
    safe_answer_callback(call.id, "عملیات لغو شد")
    safe_delete_message(call.message.chat.id, call.message.message_id)

@bot.callback_query_handler(func=lambda c: c.data.startswith('rotok_'))
def handle_rotate_confirm(call):
    try:
        cid = call.message.chat.id
        if cid not in get_admin_ids():
            return safe_answer_callback(call.id, "🔒 دسترسی غیرمجاز!", show_alert=True)
        safe_answer_callback(call.id, "⏳ در حال تعویض...")
        safe_delete_message(cid, call.message.message_id)
        parts = call.data.split('_', 2)
        if len(parts) < 3: return
        sid, old_uid = int(parts[1]), parts[2]
        wait = bot.send_message(cid, "⏳ در حال تعویض UUID و لینک سابسکریپشن...")
        ok, resp, new_uid = rotate_client_credentials(sid, old_uid)
        safe_delete_message(cid, wait.message_id)
        if ok:
            msg1, msg2, msg3 = resp
            safe_send(cid, msg1, reply_markup=get_main_reply_keyboard())
            if msg2: safe_send(cid, msg2, reply_markup=get_main_reply_keyboard())
            if msg3: safe_send(cid, msg3, reply_markup=get_main_reply_keyboard())
            conn = get_db(); srv = conn.execute('SELECT * FROM servers WHERE id=?', (sid,)).fetchone(); conn.close()
            if srv and new_uid:
                for cl in fetch_clients(dict(srv)):
                    if cl['uuid'] == new_uid:
                        show_client_info_and_keyboard(cid, cl)
                        break
        else:
            safe_send(cid, resp, reply_markup=get_main_reply_keyboard())
    except Exception as e:
        print("handle_rotate_confirm error:", e)
        safe_send(call.message.chat.id, "❌ خطایی در تعویض UUID رخ داد.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data.startswith('exempt10_'))
def handle_exempt_10m(call):
    try:
        cid = call.message.chat.id
        if cid not in get_admin_ids():
            return safe_answer_callback(call.id, "🔒 دسترسی غیرمجاز!", show_alert=True)
        iplimit_url, iplimit_token = get_iplimit_settings()
        if not iplimit_url or not iplimit_token:
            return safe_answer_callback(call.id, "⚠️ ابتدا آدرس و توکن IPLimit-Guard را در تنظیمات پنل وب وارد کنید!", show_alert=True)
        parts = call.data.split('_', 2)
        if len(parts) < 3: return
        sid, uid = int(parts[1]), parts[2]
        email = ""
        target = active_targets.get(cid)
        if target and target.get('uuid') == uid and target.get('email'):
            email = target['email']
        if not email:
            conn = get_db(); srv = conn.execute("SELECT * FROM servers WHERE id=?", (sid,)).fetchone(); conn.close()
            if srv:
                for cl in fetch_clients(dict(srv)):
                    if cl['uuid'] == uid:
                        email = cl['email']
                        break
        safe_answer_callback(call.id, "⏳ در حال ثبت معافیت ۱۰ دقیقه‌ای...")
        r = requests.post(
            f"{iplimit_url.rstrip('/')}/api/v1/exempt",
            headers={"Authorization": f"Bearer {iplimit_token}", "Content-Type": "application/json"},
            json={"email": email, "uid": uid, "minutes": 10, "reason": "UserRenew Admin Test"},
            timeout=5,
            verify=False
        )
        if r.status_code == 200:
            data = r.json()
            if data.get("ok"):
                unbanned = data.get("unbanned_ips") or []
                unban_txt = f"\n🔓 آی‌پی‌های آزادشده: `{len(unbanned)}`" if unbanned else ""
                safe_send(cid, f"🛡 **معافیت تست ۱۰ دقیقه‌ای فعال شد!**\n👤 اکانت: `{email or uid}`{unban_txt}", reply_markup=get_main_reply_keyboard())
                return
        safe_send(cid, f"❌ **خطا از سرور IPLimit-Guard:**\nکد وضعیت: `{r.status_code}`", reply_markup=get_main_reply_keyboard())
    except Exception as e:
        print("handle_exempt_10m error:", e)
        safe_send(call.message.chat.id, f"❌ **خطا در ارتباط با IPLimit-Guard:**\n`{str(e)}`", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data.startswith('cr_srv_'))
def handle_create_srv(call):
    try:
        safe_answer_callback(call.id)
        safe_delete_message(call.message.chat.id, call.message.message_id)
        sid = int(call.data.split('_')[2])
        create_states[call.message.chat.id] = {'sid': sid, 'selected': []}
        wait = bot.send_message(call.message.chat.id, "⏳ در حال دریافت پورت‌های سرور...")
        
        conn = get_db(); srv = conn.execute("SELECT * FROM servers WHERE id=?", (sid,)).fetchone(); conn.close()
        if not srv:
            safe_delete_message(call.message.chat.id, wait.message_id)
            return safe_send(call.message.chat.id, "❌ سرور یافت نشد.", reply_markup=get_main_reply_keyboard())
        srv = dict(srv)
        url = srv['host'].rstrip('/')
        if not url.startswith("http"): url = "https://" + url
        
        inbounds = []; err_debug = "نامشخص"
        with XrayTunnel(srv.get('xray_config', '')) as pxy:
            proxies = {"http": pxy, "https": pxy} if pxy else None
            s = get_session(url)
            try:
                res_login = panel_login(s, url, srv['user'], srv['password'], proxies)
                if res_login and res_login.status_code == 200:
                    inb_res = s.get(f"{url}/panel/api/inbounds/list", proxies=proxies, timeout=8)
                    if inb_res.status_code == 200: inbounds = inb_res.json().get("obj", [])
                    else: err_debug = f"ارور {inb_res.status_code}: عدم اجازه دسترسی به API"
                else: err_debug = f"ارور لاگین. وضعیت: {res_login.status_code if res_login else 'قطع ارتباط'}"
            except Exception as e: err_debug = f"ارور شبکه: {str(e)}"
        
        safe_delete_message(call.message.chat.id, wait.message_id)
        if not inbounds: return safe_send(call.message.chat.id, f"❌ **خطا در ارتباط با پنل!**\n\n📌 **دیباگ لاگ:**\n`{err_debug}`", reply_markup=get_main_reply_keyboard())
        create_states[call.message.chat.id]['inbounds'] = inbounds
        safe_send(call.message.chat.id, "🔘 **لطفاً پورت(های) مورد نظر را انتخاب کنید:**", reply_markup=get_inb_keyboard(call.message.chat.id))
    except Exception as e:
        print("handle_create_srv error:", e)
        safe_send(call.message.chat.id, "❌ خطا در دریافت پورت‌های سرور.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data.startswith('cr_'))
def handle_create_actions(call):
    try:
        action = call.data
        cid = call.message.chat.id
        st = create_states.get(cid)
        if not st:
            safe_answer_callback(call.id, "نشست منقضی شده، دوباره تلاش کنید.", show_alert=True)
            safe_send(cid, "⚠️ عملیات منقضی شد. لطفاً دوباره از منو انتخاب کنید.", reply_markup=get_main_reply_keyboard())
            return
        
        if action == "cr_cancel":
            safe_answer_callback(call.id)
            safe_delete_message(cid, call.message.message_id)
            create_states.pop(cid, None)
            safe_send(cid, "عملیات لغو شد.", reply_markup=get_main_reply_keyboard())
        elif action == "cr_all":
            safe_answer_callback(call.id)
            all_ids = [ib['id'] for ib in st.get('inbounds', [])]
            if set(st['selected']) == set(all_ids): st['selected'] = []
            else: st['selected'] = all_ids
            try: bot.edit_message_reply_markup(cid, call.message.message_id, reply_markup=get_inb_keyboard(cid))
            except: pass
        elif action == "cr_done":
            if not st['selected']: return safe_answer_callback(call.id, "حداقل یک پورت را انتخاب کنید!", show_alert=True)
            safe_answer_callback(call.id)
            safe_delete_message(cid, call.message.message_id)
            msg = bot.send_message(cid, "📝 **نام کاربری (Email) را وارد کنید:**\n(لغو)", reply_markup=types.ReplyKeyboardRemove(), parse_mode="Markdown")
            bot.register_next_step_handler(msg, cr_step_name)
        elif action.startswith('cr_inb_'):
            safe_answer_callback(call.id)
            inb_id = int(action.split('_')[2])
            if inb_id in st['selected']: st['selected'].remove(inb_id)
            else: st['selected'].append(inb_id)
            try: bot.edit_message_reply_markup(cid, call.message.message_id, reply_markup=get_inb_keyboard(cid))
            except: pass
    except Exception as e:
        print("handle_create_actions error:", e)
        safe_send(call.message.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def cr_step_name(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ لطفاً نام کاربری را بصورت متن وارد کنید (یا بنویسید: لغو):", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_name)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if m.chat.id not in create_states:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره تلاش کنید.", reply_markup=get_main_reply_keyboard())
        create_states[m.chat.id]['name'] = txt
        msg = bot.send_message(m.chat.id, "📅 **تعداد روز اعتبار را وارد کنید:**\n(0 = نامحدود)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, cr_step_days)
    except Exception as e:
        print("cr_step_name error:", e)
        create_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def cr_step_days(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد! تعداد روز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_days)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد! تعداد روز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_days)
            return
        if m.chat.id not in create_states:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره تلاش کنید.", reply_markup=get_main_reply_keyboard())
        create_states[m.chat.id]['days'] = int(txt)
        msg = bot.send_message(m.chat.id, "📦 **حجم به گیگابایت را وارد کنید:**\n(0 = نامحدود)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, cr_step_gb)
    except Exception as e:
        print("cr_step_days error:", e)
        create_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def cr_step_gb(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد! حجم (GB):", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_gb)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد! حجم (GB):", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_gb)
            return
        if m.chat.id not in create_states:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره تلاش کنید.", reply_markup=get_main_reply_keyboard())
        create_states[m.chat.id]['gb'] = int(txt)
        msg = bot.send_message(m.chat.id, "📱 **تعداد آی‌پی مجاز را وارد کنید:**\n(0 = نامحدود | لغو)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, cr_step_limit_ip)
    except Exception as e:
        print("cr_step_gb error:", e)
        create_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def cr_step_limit_ip(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد! تعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_limit_ip)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد! تعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, cr_step_limit_ip)
            return
        st = create_states.get(m.chat.id)
        if not st:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره تلاش کنید.", reply_markup=get_main_reply_keyboard())
        
        wait = bot.send_message(m.chat.id, "⏳ در حال ساخت کانفیگ در سرور...", reply_markup=types.ReplyKeyboardRemove())
        ok, response_data, uid = create_config(st['sid'], st['selected'], st['name'], st['days'], st['gb'], int(txt))
        safe_delete_message(m.chat.id, wait.message_id)
        
        if ok:
            msg1, msg2, msg3 = response_data
            safe_send(m.chat.id, msg1, reply_markup=types.ReplyKeyboardRemove())
            if msg2: safe_send(m.chat.id, msg2, reply_markup=types.ReplyKeyboardRemove())
            if msg3: safe_send(m.chat.id, msg3, reply_markup=types.ReplyKeyboardRemove())
            safe_send(m.chat.id, "عملیات با موفقیت پایان یافت.", reply_markup=get_main_reply_keyboard())
        else:
            safe_send(m.chat.id, response_data, reply_markup=get_main_reply_keyboard())
            
        create_states.pop(m.chat.id, None)
    except Exception as e:
        print("cr_step_limit_ip error:", e)
        create_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی در ساخت کانفیگ رخ داد.", reply_markup=get_main_reply_keyboard())

def step_days(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد وارد کنید.\nتعداد روز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_days)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد وارد کنید.\nتعداد روز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_days)
            return
        if m.chat.id not in step_states:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره اکانت را انتخاب کنید.", reply_markup=get_main_reply_keyboard())
        step_states[m.chat.id]['days'] = int(txt)
        msg = bot.send_message(m.chat.id, "📊 **حجم (گیگابایت):**\n(0 = نامحدود | لغو)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, step_gb)
    except Exception as e:
        print("step_days error:", e)
        step_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def step_gb(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد!\nمقدار حجم:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_gb)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد!\nمقدار حجم:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_gb)
            return
        if m.chat.id not in step_states:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره اکانت را انتخاب کنید.", reply_markup=get_main_reply_keyboard())
        step_states[m.chat.id]['gb'] = int(txt)
        msg = bot.send_message(m.chat.id, "📱 **تعداد آی‌پی مجاز را وارد کنید:**\n(0 = نامحدود | لغو)", parse_mode="Markdown", reply_markup=types.ReplyKeyboardRemove())
        bot.register_next_step_handler(msg, step_limit_ip)
    except Exception as e:
        print("step_gb error:", e)
        step_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی رخ داد.", reply_markup=get_main_reply_keyboard())

def step_limit_ip(m):
    try:
        if not m.text:
            msg = bot.reply_to(m, "❌ فقط عدد!\nتعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_limit_ip)
            return
        txt = m.text.strip()
        if txt in ["لغو", "🔄 استارت مجدد", "/start"]:
            bot.clear_step_handler_by_chat_id(m.chat.id)
            return start(m)
        if not txt.isdigit():
            msg = bot.reply_to(m, "❌ فقط عدد!\nتعداد آی‌پی مجاز:", reply_markup=types.ReplyKeyboardRemove())
            bot.register_next_step_handler(msg, step_limit_ip)
            return
        st = step_states.get(m.chat.id)
        if not st:
            return safe_send(m.chat.id, "⚠️ عملیات منقضی شد. دوباره اکانت را انتخاب کنید.", reply_markup=get_main_reply_keyboard())
        wait = bot.send_message(m.chat.id, "⏳ در حال تمدید...", reply_markup=types.ReplyKeyboardRemove())
        ok, msg_resp = perform_action(st['sid'], st['uuid'], "extend", days=st['days'], gb=st['gb'], limit_ip=int(txt))
        safe_delete_message(m.chat.id, wait.message_id)
        safe_send(m.chat.id, msg_resp, reply_markup=get_main_reply_keyboard())
        if ok:
            conn = get_db(); srv = conn.execute('SELECT * FROM servers WHERE id=?', (st['sid'],)).fetchone(); conn.close()
            if srv:
                for cl in fetch_clients(dict(srv)):
                    if cl['uuid'] == st['uuid']:
                        show_client_info_and_keyboard(m.chat.id, cl)
                        break
        step_states.pop(m.chat.id, None)
    except Exception as e:
        print("step_limit_ip error:", e)
        step_states.pop(m.chat.id, None)
        safe_send(m.chat.id, "❌ خطایی در تمدید رخ داد.", reply_markup=get_main_reply_keyboard())

@bot.callback_query_handler(func=lambda c: c.data == "ign")
def ignore_clicks(call): safe_answer_callback(call.id, "این دکمه نمایشی است 📊")

try:
    bot.set_my_commands([
        types.BotCommand("start", "🔄 استارت مجدد و نمایش منو"),
        types.BotCommand("set_sub", "🔗 تنظیم لینک سابسکریپشن")
    ])
except: pass

while True:
    try:
        bot.infinity_polling(
            timeout=20,
            long_polling_timeout=15,
            skip_pending=True,
            allowed_updates=['message', 'callback_query']
        )
    except Exception as e:
        print("Polling error, restarting in 3s:", e)
        time.sleep(3)
EOF_BOT

# ==========================================
# 3. Main Backend Script
# ==========================================
cat << 'EOF_MAIN' > main.py
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from pydantic import BaseModel
import sqlite3, uvicorn, os, glob, subprocess

for f in glob.glob('/tmp/userrenew_*.json'):
    try: os.remove(f)
    except: pass
os.system("pkill -f 'xray run -c /tmp/userrenew_'")

app = FastAPI()
DB_PATH = 'users.db'

def init_db():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute('CREATE TABLE IF NOT EXISTS servers (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, host TEXT, user TEXT, password TEXT, xray_config TEXT, allow_sell INTEGER DEFAULT 1)')
    try: c.execute("ALTER TABLE servers ADD COLUMN allow_sell INTEGER DEFAULT 1")
    except: pass
    try: c.execute("ALTER TABLE servers ADD COLUMN panel_type TEXT DEFAULT 'new'")
    except: pass
    try: c.execute("ALTER TABLE servers ADD COLUMN sub_url TEXT")
    except: pass
    c.execute('CREATE TABLE IF NOT EXISTS admin (username TEXT, password TEXT)')
    c.execute('CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT)')
    if c.execute('SELECT count(*) FROM admin').fetchone()[0] == 0:
        c.execute("INSERT INTO admin VALUES ('ADMIN_PLACEHOLDER', 'PASS_PLACEHOLDER')")
    conn.commit(); conn.close()
init_db()

class LoginModel(BaseModel): username: str; password: str
class ServerModel(BaseModel): name: str; host: str; user: str; password: str; xray_config: str; allow_sell: bool; panel_type: str = 'new'; sub_url: str = ''
class SettingsModel(BaseModel): admin_ids: str; iplimit_url: str = ""; iplimit_token: str = ""

@app.post("/api/login")
def login(data: LoginModel):
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT * FROM admin WHERE username=? AND password=?", (data.username, data.password))
    valid = c.fetchone() is not None; conn.close()
    return {"success": valid}

@app.get("/api/settings")
def get_settings():
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT key, value FROM settings WHERE key IN ('admin_ids', 'iplimit_url', 'iplimit_token')")
    rows = {r[0]: r[1] for r in c.fetchall()}; conn.close()
    return {
        "admin_ids": rows.get("admin_ids", ""),
        "iplimit_url": rows.get("iplimit_url", ""),
        "iplimit_token": rows.get("iplimit_token", "")
    }

@app.post("/api/settings")
def save_settings(s: SettingsModel):
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("INSERT OR REPLACE INTO settings (key, value) VALUES ('admin_ids', ?)", (s.admin_ids,))
    c.execute("INSERT OR REPLACE INTO settings (key, value) VALUES ('iplimit_url', ?)", (s.iplimit_url.strip(),))
    c.execute("INSERT OR REPLACE INTO settings (key, value) VALUES ('iplimit_token', ?)", (s.iplimit_token.strip(),))
    conn.commit(); conn.close(); return {"success": True}

@app.get("/api/servers")
def get_servers():
    conn = sqlite3.connect(DB_PATH); conn.row_factory = sqlite3.Row; c = conn.cursor()
    servers = [dict(r) for r in c.execute("SELECT * FROM servers ORDER BY id DESC").fetchall()]; conn.close()
    return servers

@app.post("/api/servers")
def add_server(s: ServerModel):
    sub_u = (s.sub_url or "").strip()
    if s.allow_sell and not (sub_u.startswith("http://") or sub_u.startswith("https://")):
        return {"success": False, "msg": "برای فعال کردن فروش، آدرس معتبر سابسکریپشن (http/https) الزامی است!"}
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("INSERT INTO servers (name, host, user, password, xray_config, allow_sell, panel_type, sub_url) VALUES (?, ?, ?, ?, ?, ?, ?, ?)", (s.name, s.host, s.user, s.password, s.xray_config, 1 if s.allow_sell else 0, s.panel_type, sub_u))
    conn.commit(); conn.close(); return {"success": True}

@app.put("/api/servers/{server_id}")
def edit_server(server_id: int, s: ServerModel):
    sub_u = (s.sub_url or "").strip()
    if s.allow_sell and not (sub_u.startswith("http://") or sub_u.startswith("https://")):
        return {"success": False, "msg": "برای فعال کردن فروش، آدرس معتبر سابسکریپشن (http/https) الزامی است!"}
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("UPDATE servers SET name=?, host=?, user=?, password=?, xray_config=?, allow_sell=?, panel_type=?, sub_url=? WHERE id=?", (s.name, s.host, s.user, s.password, s.xray_config, 1 if s.allow_sell else 0, s.panel_type, sub_u, server_id))
    conn.commit(); conn.close(); return {"success": True}

@app.delete("/api/servers/{server_id}")
def del_server(server_id: int):
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("DELETE FROM servers WHERE id=?", (server_id,))
    conn.commit(); conn.close(); return {"success": True}

@app.get("/api/logs")
def get_logs():
    try:
        proc = subprocess.run(
            ["journalctl", "-u", "userrenew-bot", "-n", "80", "--no-pager"],
            capture_output=True, text=True, timeout=5
        )
        return {"logs": proc.stdout or "هیچ لاگی در دسترس نیست."}
    except Exception as e:
        return {"logs": f"خطا در دریافت لاگ: {str(e)}"}

@app.get("/", response_class=HTMLResponse)
def serve_panel():
    with open("panel.html", "r", encoding="utf-8") as f: return f.read()

if __name__ == "__main__": uvicorn.run(app, host="0.0.0.0", port=PORT_PLACEHOLDER)
EOF_MAIN

# Replace Placeholders safely using Python environment variables
export B_TOK="$BOT_TOKEN"
export P_PRT="$PANEL_PORT"
export P_USR="$PANEL_USER"
export P_PWD="$PANEL_PASS"

python3 - << 'EOF'
import os

token = os.environ.get("B_TOK", "")
port = os.environ.get("P_PRT", "")
user = os.environ.get("P_USR", "")
pwd = os.environ.get("P_PWD", "")

with open('/root/UserRenew/xray_bot.py', 'r', encoding='utf-8') as f:
    c = f.read()
c = c.replace('BOT_TOKEN_PLACEHOLDER', token)
with open('/root/UserRenew/xray_bot.py', 'w', encoding='utf-8') as f:
    f.write(c)

with open('/root/UserRenew/main.py', 'r', encoding='utf-8') as f:
    c = f.read()
c = c.replace('PORT_PLACEHOLDER', port)
c = c.replace('ADMIN_PLACEHOLDER', user)
c = c.replace('PASS_PLACEHOLDER', pwd)
with open('/root/UserRenew/main.py', 'w', encoding='utf-8') as f:
    f.write(c)
EOF

# Install Python Dependencies
python3 -m venv venv
source venv/bin/activate
pip install -q telebot "requests[socks]" fastapi uvicorn pydantic

# ==========================================
# 4. Interactive CLI Menu
# ==========================================
cat << 'EOF_MENU' > /usr/bin/userrenew
#!/bin/bash
PURPLE="\e[35m"
GREEN="\e[32m"
RED="\e[31m"
CYAN="\e[36m"
YELLOW="\e[33m"
RESET="\e[0m"

change_token() {
    read -p "Enter New Bot Token: " new_token
    export NEW_TOK="$new_token"
    python3 - << 'EOF'
import os, re
token = os.environ.get("NEW_TOK", "")
with open('/root/UserRenew/xray_bot.py', 'r', encoding='utf-8') as f:
    c = f.read()
c = re.sub(r'BOT_TOKEN\s*=\s*\".*?\"', f'BOT_TOKEN = "{token}"', c)
with open('/root/UserRenew/xray_bot.py', 'w', encoding='utf-8') as f:
    f.write(c)
EOF
    systemctl restart userrenew-bot
    echo -e "${GREEN}[+] Bot token updated successfully!${RESET}"
    sleep 2
}

change_port() {
    read -p "Enter New Panel Port: " new_port
    sed -i "s/port=[0-9]*/port=$new_port/g" /root/UserRenew/main.py
    systemctl restart userrenew-panel
    echo -e "${GREEN}[+] Panel port updated to $new_port successfully!${RESET}"
    sleep 2
}

change_creds() {
    read -p "Enter New Admin Username: " new_user
    read -p "Enter New Admin Password: " new_pass
    safe_user=$(echo "$new_user" | sed "s/'/''/g")
    safe_pass=$(echo "$new_pass" | sed "s/'/''/g")
    sqlite3 /root/UserRenew/users.db "UPDATE admin SET username='$safe_user', password='$safe_pass';"
    echo -e "${GREEN}[+] Admin credentials updated successfully!${RESET}"
    sleep 2
}

uninstall_all() {
    echo -e "${RED}[!] WARNING: This will delete everything (including database).${RESET}"
    read -p "Are you sure? (y/n): " confirm
    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        systemctl stop userrenew-panel userrenew-bot
        systemctl disable userrenew-panel userrenew-bot
        rm -f /etc/systemd/system/userrenew-*
        systemctl daemon-reload
        rm -rf /root/UserRenew
        rm -f /usr/bin/userrenew
        echo -e "${GREEN}[+] UserRenew completely uninstalled.${RESET}"
        exit 0
    fi
}

while true; do
    clear
    echo -e "${CYAN}====================================================${RESET}"
    echo -e "${PURPLE}             UserRenew Management${RESET}"
    echo -e "${CYAN}====================================================${RESET}"
    echo -e "1. ${YELLOW}Change Telegram Bot Token${RESET}"
    echo -e "2. ${YELLOW}Change Panel Web Port${RESET}"
    echo -e "3. ${YELLOW}Change Panel Username & Password${RESET}"
    echo -e "4. ${GREEN}Restart Services${RESET}"
    echo -e "5. ${RED}Uninstall Entire System${RESET}"
    echo -e "6. Exit"
    echo -e "${CYAN}====================================================${RESET}"
    read -p "Select an option [1-6]: " choice
    case $choice in
        1) change_token ;;
        2) change_port ;;
        3) change_creds ;;
        4) systemctl restart userrenew-panel userrenew-bot && echo -e "${GREEN}[+] Services Restarted!${RESET}" && sleep 2 ;;
        5) uninstall_all ;;
        6) exit 0 ;;
        *) echo -e "${RED}Invalid option!${RESET}" && sleep 1 ;;
    esac
done
EOF_MENU
chmod +x /usr/bin/userrenew

# ==========================================
# 5. Systemd Services
# ==========================================
cat << 'EOF_PANEL_SVC' > /etc/systemd/system/userrenew-panel.service
[Unit]
Description=UserRenew Panel Web
After=network.target
[Service]
WorkingDirectory=/root/UserRenew
ExecStart=/root/UserRenew/venv/bin/python /root/UserRenew/main.py
Restart=always
[Install]
WantedBy=multi-user.target
EOF_PANEL_SVC

cat << 'EOF_BOT_SVC' > /etc/systemd/system/userrenew-bot.service
[Unit]
Description=UserRenew Telegram Bot
After=network.target
[Service]
WorkingDirectory=/root/UserRenew
ExecStart=/root/UserRenew/venv/bin/python /root/UserRenew/xray_bot.py
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
EOF_BOT_SVC

systemctl daemon-reload
systemctl enable userrenew-panel userrenew-bot > /dev/null 2>&1
systemctl restart userrenew-panel userrenew-bot

IPV4=$(curl -4 -s icanhazip.com || curl -s -4 ifconfig.me)

echo -e "${GREEN}====================================================${RESET}"
echo -e "${GREEN}   Installation Completed Successfully!${RESET}"
echo -e "${PURPLE}[+] Panel URL:${RESET} http://$IPV4:$PANEL_PORT"
echo -e "${PURPLE}[+] Admin Username:${RESET} $PANEL_USER"
echo -e "${PURPLE}[+] Type ${GREEN}userrenew${PURPLE} in terminal for CLI menu.${RESET}"
echo -e "${GREEN}====================================================${RESET}"
