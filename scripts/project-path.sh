#!/bin/bash
# macOS Bash's builtin pwd -P can retain incorrect directory casing.
# Use the system pwd so Next.js receives the filesystem's actual path.
task_check_project_path() {
  local task_requested_root="$1" task_resolved_root
  if ! task_resolved_root="$(cd -P -- "$task_requested_root" && /bin/pwd -P)"; then
    printf '无法解析项目真实路径：%s\n' "$task_requested_root" >&2
    return 1
  fi
  if [[ ! -f "$task_resolved_root/package.json" || ! -f "$task_resolved_root/env.mjs" ]]; then
    printf '项目路径无效，缺少 package.json 或 env.mjs：%s\n' "$task_resolved_root" >&2
    return 1
  fi
  if [[ "$task_requested_root" != "$task_resolved_root" ]]; then
    printf '项目路径与真实路径不一致，已自动修正：\n  %s\n  → %s\n' "$task_requested_root" "$task_resolved_root"
  else
    printf '项目路径检查通过：%s\n' "$task_resolved_root"
  fi
  cd -P -- "$task_resolved_root" || return 1
  task_root="$task_resolved_root"
}
