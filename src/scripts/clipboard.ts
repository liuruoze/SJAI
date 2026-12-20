/**
 * 通用复制函数：兼容内网 HTTP 非安全上下文。
 * 优先 navigator.clipboard（仅 HTTPS/localhost 可用），失败降级 execCommand('copy')。
 * 返回是否真正复制成功，调用方据此提示，避免"假成功"。
 */
export async function copyText(text: string): Promise<boolean> {
  // 1) 现代 Clipboard API（安全上下文）
  try {
    if (navigator.clipboard && window.isSecureContext) {
      await navigator.clipboard.writeText(text);
      return true;
    }
  } catch (_) { /* 降级 */ }

  // 2) 降级：临时 textarea + execCommand，兼容 http://10.x.x.x:8080/
  try {
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.setAttribute('readonly', '');
    ta.style.position = 'fixed';
    ta.style.top = '-9999px';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    ta.setSelectionRange(0, ta.value.length);
    const ok = document.execCommand('copy');
    document.body.removeChild(ta);
    return ok;
  } catch (_) {
    return false;
  }
}

/** 显示 toast 提示（模块级 timer，避免连续点击时前一次定时器提前关闭新提示） */
let toastTimer: number | undefined;
export function showToast(msg: string, duration = 2200): void {
  const toast = document.getElementById('toast');
  if (!toast) return;
  if (toastTimer !== undefined) window.clearTimeout(toastTimer);
  toast.textContent = msg;
  toast.classList.add('show');
  toastTimer = window.setTimeout(() => {
    toast.classList.remove('show');
    toastTimer = undefined;
  }, duration);
}
