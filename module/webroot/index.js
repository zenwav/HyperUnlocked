//# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
//# Read LICENSE_NOTICE.txt for further info.

import { exec, toast } from './assets/kernelsu.js';

const MODULE_DIR = '/data/adb/modules/HyperUnlocked';
const SHELL_PATH = '/data/adb/ap/bin:/data/adb/ksu/bin:/data/adb/magisk:$PATH';

const state = {
    status: {},
    warningResolver: null,
};

function getTerminalElement() {
    return document.getElementById('terminalOutput');
}

function appendTerminalLine(text, type = '') {
    const terminal = getTerminalElement();
    if (!terminal) return;

    const line = document.createElement('div');
    line.className = `terminal-line ${type}`.trim();
    line.textContent = text;
    terminal.appendChild(line);
    terminal.scrollTop = terminal.scrollHeight;
}

function appendChunk(chunk, type = '') {
    const normalized = String(chunk || '').replace(/\r/g, '');
    if (!normalized) return;

    normalized.split('\n').forEach((line) => {
        if (line !== '') appendTerminalLine(line, type);
    });
}

function buildCommand(command) {
    return `if [ -d "${MODULE_DIR}" ]; then cd "${MODULE_DIR}"; fi; ${command}`;
}

function normalizeCommand(command) {
    return String(command || '').trim().replace(/\s+/g, ' ');
}

async function runShellCommand(command, { silent = false } = {}) {
    if (!command || typeof command !== 'string') {
        if (!silent) appendTerminalLine('[js] Invalid command', 'error');
        return { errno: 1, stdout: '', stderr: 'Invalid command' };
    }

    if (!silent) appendTerminalLine(`$ ${command}`, 'command');

    try {
        const { errno, stdout, stderr } = await exec(buildCommand(command), {
            env: { PATH: SHELL_PATH },
        });

        if (!silent) {
            appendChunk(stdout);
            appendChunk(stderr, 'error');
            if (errno !== 0) {
                appendTerminalLine(`[exit ${errno}]`, 'error');
            }
        }

        if (errno !== 0) toast(`Command exited with ${errno}`);
        return { errno, stdout, stderr };
    } catch (error) {
        const message = error?.message || String(error);
        if (!silent) appendTerminalLine(`[js] ${message}`, 'error');
        toast('Unexpected JS error');
        return { errno: 1, stdout: '', stderr: message };
    }
}

function clearTerminal() {
    const terminal = getTerminalElement();
    if (terminal) terminal.textContent = '';
}

function parseStatus(stdout = '') {
    const parsed = {};

    String(stdout)
        .replace(/\r/g, '')
        .split('\n')
        .forEach((line) => {
            const idx = line.indexOf('=');
            if (idx <= 0) return;
            const key = line.slice(0, idx).trim();
            const value = line.slice(idx + 1).trim();
            if (key) parsed[key] = value;
        });

    return parsed;
}

function updateSubtitleFromStatus(status) {
    const subtitle = document.getElementById('headerSubtitle');
    if (!subtitle) return;

    const version = status.version;
    const versionCode = status.versionCode;

    if (version && versionCode) subtitle.textContent = `${version} (${versionCode})`;
    else if (version) subtitle.textContent = version;
    else subtitle.textContent = 'Version unavailable';
}

async function refreshStatus({ silent = true } = {}) {
    const result = await runShellCommand('sh webui.sh status', { silent });
    if (!result || typeof result.stdout !== 'string') return result;

    state.status = parseStatus(result.stdout);
    updateSubtitleFromStatus(state.status);
    return result;
}

function isStatusCommand(command) {
    return /^sh\s+webui\.sh\s+status\b/.test(normalizeCommand(command));
}

function ensureWarningModalClosed() {
    const modal = document.getElementById('warningModal');
    if (modal) modal.classList.add('hidden');
}

function setMainBlur(enabled) {
    document.querySelector('main')?.classList.toggle('blurred', enabled);
}

function closeWarningModal(confirmed) {
    ensureWarningModalClosed();
    setMainBlur(false);

    const resolver = state.warningResolver;
    state.warningResolver = null;
    if (resolver) resolver(Boolean(confirmed));
}

function showWarningModal({ title, description }) {
    const modal = document.getElementById('warningModal');
    const modalTitle = document.getElementById('warningModalTitle');
    const modalDescription = document.getElementById('warningModalDescription');

    if (!modal || !modalTitle || !modalDescription) {
        return Promise.resolve(window.confirm(`${title}\n\n${description}`));
    }

    if (state.warningResolver) {
        state.warningResolver(false);
        state.warningResolver = null;
    }

    modalTitle.textContent = title;
    modalDescription.textContent = description;
    modal.classList.remove('hidden');
    setMainBlur(true);

    return new Promise((resolve) => {
        state.warningResolver = resolve;
    });
}

function setupWarningModalInteractions() {
    const modal = document.getElementById('warningModal');
    if (!modal) return;

    modal.addEventListener('click', (event) => {
        if (event.target === modal) closeWarningModal(false);
    });
}

async function executeShell(command) {
    const result = await runShellCommand(command, { silent: false });

    if (isStatusCommand(command) && typeof result.stdout === 'string') {
        state.status = parseStatus(result.stdout);
        updateSubtitleFromStatus(state.status);
    }

    return result;
}

async function initWebUI() {
    appendTerminalLine('[-] HyperUnlocked WebUI ready.');
    appendTerminalLine(`[-] Working directory: ${MODULE_DIR}`);

    setupWarningModalInteractions();
    await refreshStatus({ silent: false });
}

let titleClickCount = 0;
let titleClickTimer = null;

function handleTitleClick() {
    titleClickCount++;
    clearTimeout(titleClickTimer);

    if (titleClickCount >= 4) {
        titleClickCount = 0;
        showWarningModal({
            title: 'Hello there!',
            description: 'Made by ukriu :3\noh and webui also by dvop i guess',
        });
        return;
    }

    titleClickTimer = setTimeout(() => {
        titleClickCount = 0;
    }, 1000);
}

window.handleTitleClick = handleTitleClick;

window.executeShell = executeShell;
window.clearTerminal = clearTerminal;
window.initWebUI = initWebUI;
window.closeWarningModal = closeWarningModal;
