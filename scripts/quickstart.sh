#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="075"
SKILL_SLUG="hr-employee-data-privacy-compliance"
REPO_URL="https://github.com/vbc-official/hr-employee-data-privacy-compliance.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh mục dữ liệu nhân sự đang thu thập" "Dữ liệu cơ bản (họ tên, CCCD, địa chỉ, tài khoản ngân hàng) và Dữ liệu nhạy cảm (sức khỏe, khám thai/ốm đau, lý lịch tư pháp, sinh trắc học vân tay/khuôn mặt, định vị GPS)."
  printf '  - %s: %s\n' "Mục đích và hệ thống lưu trữ" "Tuyển dụng, tính lương, khai báo BHXH/Thuế, chấm công; lưu trên server nội bộ hay Cloud nước ngoài."
  printf '  - %s: %s\n' "Bên thứ ba tiếp nhận dữ liệu" "Công ty kiểm toán, đơn vị tính lương thuê ngoài (Payroll Outsourcing), công ty bảo hiểm sức khỏe, tập đoàn mẹ ở nước ngoài."
  printf '  - %s: %s\n' "Thời hạn lưu trữ và hủy dữ liệu" "Thời gian lưu giữ hồ sơ ứng viên không trúng tuyển và hồ sơ nhân viên đã nghỉ việc."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng kiểm kê luồng dữ liệu nhân sự (HR Data Mapping) phân loại dữ liệu cơ bản và nhạy cảm."
  printf '%s\n' "2. [ ] Thông báo bảo vệ dữ liệu cá nhân & Phiếu đồng ý xử lý dữ liệu dành cho Ứng viên và Nhân viên."
  printf '%s\n' "3. [ ] Khung nội dung Hồ sơ đánh giá tác động (DPIA) và Hồ sơ chuyển dữ liệu ra nước ngoài."
  printf '%s\n' "4. [ ] Điều khoản mẫu Thỏa thuận xử lý dữ liệu (DPA) ký với nhà cung cấp dịch vụ HR/Payroll/Bảo hiểm."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
