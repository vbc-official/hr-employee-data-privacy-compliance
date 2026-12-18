#!/usr/bin/env python3
"""Python runner and input validator for hr-employee-data-privacy-compliance."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "075",
  "slug": "hr-employee-data-privacy-compliance",
  "title": "Tuân thủ bảo vệ dữ liệu cá nhân người lao động (Luật BVDLCN 2025)",
  "description": "Thiết lập chính sách, biểu mẫu đồng ý xử lý dữ liệu, đánh giá tác động xử lý dữ liệu cá nhân (DPIA) và quy trình kiểm soát dữ liệu nhân sự (hồ sơ ứng viên, nhân viên, dữ liệu sinh trắc học chấm công, sức khỏe) tuân thủ Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 & Nghị định 356/2025/NĐ-CP.",
  "category": "Nhân sự, Lao động, Lương & BHXH 2026",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Danh mục dữ liệu nhân sự đang thu thập",
      "detail": "Dữ liệu cơ bản (họ tên, CCCD, địa chỉ, tài khoản ngân hàng) và Dữ liệu nhạy cảm (sức khỏe, khám thai/ốm đau, lý lịch tư pháp, sinh trắc học vân tay/khuôn mặt, định vị GPS)."
    },
    {
      "field": "Mục đích và hệ thống lưu trữ",
      "detail": "Tuyển dụng, tính lương, khai báo BHXH/Thuế, chấm công; lưu trên server nội bộ hay Cloud nước ngoài."
    },
    {
      "field": "Bên thứ ba tiếp nhận dữ liệu",
      "detail": "Công ty kiểm toán, đơn vị tính lương thuê ngoài (Payroll Outsourcing), công ty bảo hiểm sức khỏe, tập đoàn mẹ ở nước ngoài."
    },
    {
      "field": "Thời hạn lưu trữ và hủy dữ liệu",
      "detail": "Thời gian lưu giữ hồ sơ ứng viên không trúng tuyển và hồ sơ nhân viên đã nghỉ việc."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm kê và phân loại dữ liệu cá nhân nhân sự (Data Mapping)",
      "actions": [
        "Lập bảng kiểm kê toàn bộ vòng đời dữ liệu từ lúc ứng tuyển (CV) -> thử việc -> chính thức -> nghỉ việc.",
        "Đánh dấu rõ các dữ liệu cá nhân nhạy cảm: Giấy khám sức khỏe, Hồ sơ BHXH ốm đau/thai sản, Phiếu lý lịch tư pháp, Dữ liệu vân tay/khuôn mặt chấm công, Thông tin lương thưởng."
      ]
    },
    {
      "stepTitle": "Ban hành Thông báo xử lý dữ liệu và thu thập Sự đồng ý hợp lệ",
      "actions": [
        "Soạn Thông báo bảo vệ dữ liệu cá nhân (Privacy Notice) dành cho Ứng viên và Nhân viên nêu rõ mục đích, loại dữ liệu, thời gian lưu trữ và quyền của chủ thể dữ liệu.",
        "Thu thập Văn bản xác nhận đồng ý (Consent Form) rõ ràng, tự nguyện (đặc biệt khi dùng dữ liệu sinh trắc học chấm công, đăng hình ảnh nhân viên truyền thông, hoặc mua bảo hiểm sức khỏe qua bên thứ ba)."
      ]
    },
    {
      "stepTitle": "Thiết lập kiểm soát chia sẻ bên thứ ba và chuyển dữ liệu ra nước ngoài",
      "actions": [
        "Ký Thỏa thuận xử lý dữ liệu (DPA - Data Processing Agreement) với nhà cung cấp phần mềm HRIS, Payroll, công ty bảo hiểm.",
        "Nếu chuyển dữ liệu nhân sự ra nước ngoài (server đặt ngoài Việt Nam hoặc gửi về công ty mẹ): lập và nộp Hồ sơ đánh giá tác động chuyển dữ liệu cá nhân ra nước ngoài gửi cơ quan chuyên trách (Bộ Công an - Cục A05) trong thời hạn 60 ngày kể từ ngày tiến hành xử lý."
      ]
    },
    {
      "stepTitle": "Lập Hồ sơ đánh giá tác động xử lý dữ liệu cá nhân (DPIA)",
      "actions": [
        "Xây dựng bộ Hồ sơ DPIA tại doanh nghiệp mô tả biện pháp kỹ thuật và tổ chức bảo vệ dữ liệu nhân sự (phân quyền truy cập bảng lương, mã hóa hồ sơ sức khỏe).",
        "Nộp Hồ sơ DPIA tới cơ quan có thẩm quyền trong vòng 60 ngày kể từ ngày bắt đầu xử lý dữ liệu theo quy định."
      ]
    },
    {
      "stepTitle": "Thiết lập quy trình xóa/hủy dữ liệu và ứng phó sự cố",
      "actions": [
        "Quy định thời hạn tiêu hủy CV ứng viên không đạt (ví dụ sau 6-12 tháng trừ khi ứng viên đồng ý lưu vào kho nhân tài) và tuân thủ thời hạn lưu trữ kế toán/lao động với nhân viên đã nghỉ việc.",
        "Xây dựng quy trình thông báo vi phạm quy định bảo vệ dữ liệu trong vòng 72 giờ khi xảy ra sự cố rò rỉ dữ liệu nhân sự."
      ]
    }
  ],
  "rules": [
    "Mốc thời gian pháp lý 60 ngày: Nộp Hồ sơ DPIA và Hồ sơ đánh giá tác động chuyển dữ liệu ra nước ngoài trong vòng 60 ngày kể từ ngày tiến hành xử lý/chuyển dữ liệu.",
    "Mốc thời gian ứng phó sự cố: Thông báo cho Bộ Công an (A05) chậm nhất 72 giờ sau khi xảy ra hành vi vi phạm quy định bảo vệ dữ liệu cá nhân.",
    "Nguyên tắc tối thiểu hóa dữ liệu (Data Minimization): Chỉ thu thập dữ liệu thực sự cần thiết cho mục đích tuyển dụng, quản lý lao động và tuân thủ pháp luật (không thu thập sổ hộ khẩu/giấy tờ không liên quan)."
  ],
  "pitfalls": [
    "Bắt nhân viên quét vân tay/khuôn mặt hoặc đăng ảnh hoạt động công ty lên mạng xã hội nhưng chưa có thông báo và văn bản đồng ý rõ ràng.",
    "Sử dụng hệ thống HRIS/Email đặt máy chủ tại nước ngoài hoặc gửi bảng lương về tập đoàn mẹ mà chưa nộp Hồ sơ chuyển dữ liệu ra nước ngoài.",
    "Gửi bảng lương tổng hoặc danh sách hồ sơ bệnh án của nhân viên qua nhóm chat chung hoặc cho những người không có thẩm quyền truy cập."
  ],
  "checklist": [
    "Bảng kiểm kê luồng dữ liệu nhân sự (HR Data Mapping) phân loại dữ liệu cơ bản và nhạy cảm.",
    "Thông báo bảo vệ dữ liệu cá nhân & Phiếu đồng ý xử lý dữ liệu dành cho Ứng viên và Nhân viên.",
    "Khung nội dung Hồ sơ đánh giá tác động (DPIA) và Hồ sơ chuyển dữ liệu ra nước ngoài.",
    "Điều khoản mẫu Thỏa thuận xử lý dữ liệu (DPA) ký với nhà cung cấp dịch vụ HR/Payroll/Bảo hiểm."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
