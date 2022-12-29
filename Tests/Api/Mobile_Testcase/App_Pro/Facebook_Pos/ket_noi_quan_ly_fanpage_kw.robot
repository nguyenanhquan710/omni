*** Settings ***
Resource        ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../../../Api/Mobile/api_dang_nhap.robot
Resource        ../../../../../Api/api_access.robot
Resource        ../../../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
*** Variables ***

*** Keywords ***
Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable      ${bearertoken}     ${bearertoken}
    set test variable      ${resp.cookies}     ${resp.cookies}


Kiểm tra người dùng đã được tạo
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}    ${branch_name}=default
    ${check}    get user id by username     ${ten_nguoi_dung}
    ${sdt}   generate random string    7    [NUMBERS]
    run keyword if     '${check}'=='0'    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân    branch_name=${branch_name}

Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng
    [Arguments]     ${ten_nguoi_dung}     ${BranchId}     ${quyen_dat_hang}     ${quyen_hoa_don}
    ${dict}    Create Dictionary      Invoice_Create=${quyen_hoa_don}     Invoice_Read=${quyen_hoa_don}      Order_Create=${quyen_dat_hang}      Order_Read=${quyen_dat_hang}
    Phân quyền cho người dùng         ${ten_nguoi_dung}      ${dict}     ${BranchId}
