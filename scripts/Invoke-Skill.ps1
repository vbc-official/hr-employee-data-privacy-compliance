<#
.SYNOPSIS
PowerShell runner for standalone skill repository hr-employee-data-privacy-compliance.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/hr-employee-data-privacy-compliance'
)

$ErrorActionPreference = 'Stop'
$SkillId = '075'
$SkillSlug = 'hr-employee-data-privacy-compliance'
$RepoUrl = 'https://github.com/vbc-official/hr-employee-data-privacy-compliance.git'

$RequiredInputs = @(
    @{ Field = 'Danh mục dữ liệu nhân sự đang thu thập'; Detail = 'Dữ liệu cơ bản (họ tên, CCCD, địa chỉ, tài khoản ngân hàng) và Dữ liệu nhạy cảm (sức khỏe, khám thai/ốm đau, lý lịch tư pháp, sinh trắc học vân tay/khuôn mặt, định vị GPS).' },
    @{ Field = 'Mục đích và hệ thống lưu trữ'; Detail = 'Tuyển dụng, tính lương, khai báo BHXH/Thuế, chấm công; lưu trên server nội bộ hay Cloud nước ngoài.' },
    @{ Field = 'Bên thứ ba tiếp nhận dữ liệu'; Detail = 'Công ty kiểm toán, đơn vị tính lương thuê ngoài (Payroll Outsourcing), công ty bảo hiểm sức khỏe, tập đoàn mẹ ở nước ngoài.' },
    @{ Field = 'Thời hạn lưu trữ và hủy dữ liệu'; Detail = 'Thời gian lưu giữ hồ sơ ứng viên không trúng tuyển và hồ sơ nhân viên đã nghỉ việc.' }
)
$Checklist = @(
    'Bảng kiểm kê luồng dữ liệu nhân sự (HR Data Mapping) phân loại dữ liệu cơ bản và nhạy cảm.',
    'Thông báo bảo vệ dữ liệu cá nhân & Phiếu đồng ý xử lý dữ liệu dành cho Ứng viên và Nhân viên.',
    'Khung nội dung Hồ sơ đánh giá tác động (DPIA) và Hồ sơ chuyển dữ liệu ra nước ngoài.',
    'Điều khoản mẫu Thỏa thuận xử lý dữ liệu (DPA) ký với nhà cung cấp dịch vụ HR/Payroll/Bảo hiểm.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm kê và phân loại dữ liệu cá nhân nhân sự (Data Mapping)'; Actions = @('Lập bảng kiểm kê toàn bộ vòng đời dữ liệu từ lúc ứng tuyển (CV) -> thử việc -> chính thức -> nghỉ việc.', 'Đánh dấu rõ các dữ liệu cá nhân nhạy cảm: Giấy khám sức khỏe, Hồ sơ BHXH ốm đau/thai sản, Phiếu lý lịch tư pháp, Dữ liệu vân tay/khuôn mặt chấm công, Thông tin lương thưởng.') },
    @{ Step = 'Ban hành Thông báo xử lý dữ liệu và thu thập Sự đồng ý hợp lệ'; Actions = @('Soạn Thông báo bảo vệ dữ liệu cá nhân (Privacy Notice) dành cho Ứng viên và Nhân viên nêu rõ mục đích, loại dữ liệu, thời gian lưu trữ và quyền của chủ thể dữ liệu.', 'Thu thập Văn bản xác nhận đồng ý (Consent Form) rõ ràng, tự nguyện (đặc biệt khi dùng dữ liệu sinh trắc học chấm công, đăng hình ảnh nhân viên truyền thông, hoặc mua bảo hiểm sức khỏe qua bên thứ ba).') },
    @{ Step = 'Thiết lập kiểm soát chia sẻ bên thứ ba và chuyển dữ liệu ra nước ngoài'; Actions = @('Ký Thỏa thuận xử lý dữ liệu (DPA - Data Processing Agreement) với nhà cung cấp phần mềm HRIS, Payroll, công ty bảo hiểm.', 'Nếu chuyển dữ liệu nhân sự ra nước ngoài (server đặt ngoài Việt Nam hoặc gửi về công ty mẹ): lập và nộp Hồ sơ đánh giá tác động chuyển dữ liệu cá nhân ra nước ngoài gửi cơ quan chuyên trách (Bộ Công an - Cục A05) trong thời hạn 60 ngày kể từ ngày tiến hành xử lý.') },
    @{ Step = 'Lập Hồ sơ đánh giá tác động xử lý dữ liệu cá nhân (DPIA)'; Actions = @('Xây dựng bộ Hồ sơ DPIA tại doanh nghiệp mô tả biện pháp kỹ thuật và tổ chức bảo vệ dữ liệu nhân sự (phân quyền truy cập bảng lương, mã hóa hồ sơ sức khỏe).', 'Nộp Hồ sơ DPIA tới cơ quan có thẩm quyền trong vòng 60 ngày kể từ ngày bắt đầu xử lý dữ liệu theo quy định.') },
    @{ Step = 'Thiết lập quy trình xóa/hủy dữ liệu và ứng phó sự cố'; Actions = @('Quy định thời hạn tiêu hủy CV ứng viên không đạt (ví dụ sau 6-12 tháng trừ khi ứng viên đồng ý lưu vào kho nhân tài) và tuân thủ thời hạn lưu trữ kế toán/lao động với nhân viên đã nghỉ việc.', 'Xây dựng quy trình thông báo vi phạm quy định bảo vệ dữ liệu trong vòng 72 giờ khi xảy ra sự cố rò rỉ dữ liệu nhân sự.') }
)
$Rules = @(
    'Mốc thời gian pháp lý 60 ngày: Nộp Hồ sơ DPIA và Hồ sơ đánh giá tác động chuyển dữ liệu ra nước ngoài trong vòng 60 ngày kể từ ngày tiến hành xử lý/chuyển dữ liệu.',
    'Mốc thời gian ứng phó sự cố: Thông báo cho Bộ Công an (A05) chậm nhất 72 giờ sau khi xảy ra hành vi vi phạm quy định bảo vệ dữ liệu cá nhân.',
    'Nguyên tắc tối thiểu hóa dữ liệu (Data Minimization): Chỉ thu thập dữ liệu thực sự cần thiết cho mục đích tuyển dụng, quản lý lao động và tuân thủ pháp luật (không thu thập sổ hộ khẩu/giấy tờ không liên quan).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Tuân thủ bảo vệ dữ liệu cá nhân người lao động (Luật BVDLCN 2025)'
            Category = 'Nhân sự, Lao động, Lương & BHXH 2026'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
