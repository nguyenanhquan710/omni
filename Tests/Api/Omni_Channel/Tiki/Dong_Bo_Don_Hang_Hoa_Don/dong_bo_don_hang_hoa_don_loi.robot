*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Login qua API

*** Test Cases ***
[Tiki] Đồng bộ đơn hàng qua danh sách lỗi chưa liên kết hàng hoá với KV
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn TIKI và KiotViet
    [Tags]    omni   order    tiki    KOL-1824     smoke    dev    system