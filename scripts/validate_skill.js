#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
