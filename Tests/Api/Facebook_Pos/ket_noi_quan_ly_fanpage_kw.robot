*** Settings ***
Resource        .../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../Common/Lib/common_keywords.robot
Resource        ../../../Api/api_access.robot
Resource        ../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource        ../../../Api/api_cpanel_dev_qlkv.robot
Resource        ../../../Api/Mobile/api_dang_nhap.robot

*** Variables ***
*** Keywords ***
Lấy access token của fanpage theo tên fanpage
    [Arguments]    ${ten_page}
    ${response}    Lấy thông tin các Facebook Fanpage của tài khoản facebook       ${access_token_user_fb}
    ${access_token}    get value from json  ${response.json()}    $..data[?(@.name == '${ten_page}')].access_token
    set test variable    ${access_token}    ${access_token}[0]
    [Return]    ${access_token}

Thêm nhiều kết nối Fanpage Facebook
    [Arguments]    ${fanpage_id_list}    ${fanpage_name_list}    ${access_token_list}
    ${lenght}    get length     ${fanpage_id_list}
    ${log}    create list
    FOR    ${i}    IN RANGE    ${lenght}
        ${resp}    ${x1}    run keyword and ignore error     Thêm kết nối shop theo fanpage id    ${fanpage_id_list}[${i}]     ${fanpage_name_list}[${i}]     access_token=${access_token_list}[${i}]
#        sleep    10s
        append to list    ${log}      ${resp}
        append to list    ${log}      ${x1}
    END
    log    ${log}

Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable      ${bearertoken}     ${bearertoken}
    set test variable      ${resp.cookies}     ${resp.cookies}

Kiểm tra thông tin kết nối tại Connect Facebook Fanpage
    [Arguments]    @{check_msg}
    ${resp}     Lấy Thông Tin Kết Nối Facebook Fanpage
    should contains    ${resp.text}     @{check_msg}

Kiểm tra người dùng đã được tạo
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}    ${branch_name}=default
    ${check}    get user id by username     ${ten_nguoi_dung}
    ${sdt}   generate random string    7    [NUMBERS]
    run keyword if     '${check}'=='0'    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân    branch_name=${branch_name}

Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng
    [Arguments]     ${ten_nguoi_dung}     ${BranchId}     ${quyen_dat_hang}     ${quyen_hoa_don}
    ${dict}    Create Dictionary      Invoice_Create=${quyen_hoa_don}     Invoice_Read=${quyen_hoa_don}      Order_Create=${quyen_dat_hang}      Order_Read=${quyen_dat_hang}
    Phân quyền cho người dùng         ${ten_nguoi_dung}      ${dict}     ${BranchId}

Đăng nhập bằng tài khoản nhân viên
    [Arguments]     ${input_username}     ${input_password}
    ${bearertoken}          Get BearerToken with other user     ${input_username}     ${input_password}
    set test variable        ${bearertoken}     ${bearertoken}

Đổi chi nhánh trên app
    ${resp1}      API Đổi chi nhánh from app       Chi nhánh A
    ${bearertoken}    set variable     Bearer ${resp1.json()['BearerToken']}
    set test variable        ${bearertoken}     ${bearertoken}

Kiểm tra quyền hiển thị đơn hàng ở chi nhánh có quyền xem danh sách + tạo hóa đơn và đặt hàng
    ${resp1}       Get Currentsession user from app
    ${tao_HĐ}      Get Data From Response Json         ${resp1.json()}     $..Invoice_Create
    Should be equal as strings       ${tao_HĐ}                     True
    ${xem_danh_sach_HĐ}      Get Data From Response Json         ${resp1.json()}       $..Invoice_Read
    Should be equal as strings       ${xem_danh_sach_HĐ}          True
    ${tao_ĐH}      Get Data From Response Json         ${resp1.json()}      $..Order_Create
    Should be equal as strings       ${tao_ĐH}                     True
    ${xem_danh_sach_ĐH}      Get Data From Response Json         ${resp1.json()}       $..Order_Read
    Should be equal as strings       ${xem_danh_sach_ĐH}          True

Kiểm tra quyền hiển thị đơn hàng ở chi nhánh không có quyền xem danh sách + tạo hóa đơn và đặt hàng
    ${resp1}       Get Currentsession user from app
    Should Not Contain          ${resp1.text}             "Invoice_Create"
    Should Not Contain            ${resp1.text}           "Invoice_Read
    Should Not Contain            ${resp1.text}           "Order_Create"
    Should Not Contain           ${resp1.text}            "Order_Read"

Kiểm tra gian hàng hết hạn gói sàn TMĐT
   # [Arguments]         ${expired_date}
    ${resp1}      Lấy thông tin hợp đồng sàn TMĐT và Facebook
    ${expired_date_san}       Get Data From Response Json         ${resp1.json()}        $[?(@.Key=='OmniChannel')].ExpiredDate
    ${lst_expired_date_san}   get regexp matches      ${expired_date_san}      \\d{4}-\\d{2}-\\d{2}
    ${ngay_het_han_san}           Convert date         ${lst_expired_date_san}[0]       result_format=epoch
    ${current_date}           get current date
    ${ngay_hien_tai}          Convert date          ${current_date}          result_format=epoch
    #Should Be True            ${ngay_het_han_san}<${ngay_hien_tai}

Kiểm tra gian hàng còn hạn gói Facebook
    ${resp1}      Lấy thông tin hợp đồng sàn TMĐT và Facebook
    ${expired_date_FB}        Get Data From Response Json         ${resp1.json()}        $[?(@.Key=='FacebookPOS')].ExpiredDate
    ${lst_expired_date_FB}    get regexp matches       ${expired_date_FB}      \\d{4}-\\d{2}-\\d{2}
    ${ngay_het_han_FB}        Convert date         ${lst_expired_date_FB}[0]        result_format=epoch
    ${current_date}           get current date
    ${ngay_hien_tai}          Convert date          ${current_date}          result_format=epoch
    Should Be True            ${ngay_het_han_FB}>${ngay_hien_tai}