*** Settings ***
Resource                ../../../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource                ../../../../../Api/import.robot
Resource                ../../../../../Common/Lib/common_keywords.robot
Resource                ../../../../../Api/Mobile_Pro/khuyen_mai_don_hang.robot
*** Variables ***
*** Keywords ***
Kiểm tra chương trình khuyến mại giá bán theo số lượng mua VNĐ
    [Arguments]     ${campaign_name}    ${gia_sp_sau_km}=20000      ${gia_giam}=10000      ${campaign_code}=random
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'        Tạo chương trình khuyến mại giá bán theo số lượng mua
    ...    ${campaign_name}    ${gia_sp_sau_km}=20000      ${gia_giam}=10000      ${campaign_code}=random

Tạo đơn đặt hàng giảm giá hàng hóa % và KM mua hàng giảm giá hàng %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    ${resp}     Tạo đơn đặt hàng mobile có KM đơn hàng theo hàng hóa % và KM mua hàng giảm giá hàng %
    ...      ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn đặt hàng với hàng hóa có nhiều dòng giảm giá hóa đơn %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh_1}    ${ma_hh_2}     ${so_luong_hh_2}    ${promotion_code_1}
    ${resp}      Tạo đơn hàng mobile có giảm giá hóa đơn theo % hàng hóa 2 dòng
    ...      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh_1}    ${ma_hh_2}     ${so_luong_hh_2}    ${promotion_code_1}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn hàng giảm giá theo số lượng mua + giảm giá hóa đơn theo VNĐ
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
    ${resp}      Tạo đơn đặt hàng mobile áp dụng KM mua hàng giá bán theo số lượng mua và KM hóa đơn
    ...     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra CTKM giảm giá theo số lượng mua đã được tạo
    [Arguments]    ${campaign_name}    ${campaign_code}     ${ma_hh_giam_gia}      ${so_luong_hh1}      ${giam_gia_1}    ${so_luong_hh2}     ${giam_gia_2}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng hóa theo số lượng mua
    ...    ${campaign_name}     ${ma_hh_giam_gia}      ${so_luong_hh1}      ${giam_gia_1}    ${so_luong_hh2}     ${giam_gia_2}     ${campaign_code}

Tạo đơn đặt hàng áp dụng KM hóa đơn VNĐ và %
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
    ${resp}      Tạo đơn đặt hàng mobile áp dụng gộp KM hóa đơn VNĐ và %     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra chương trình khuyến mại giảm giá % đã được tạo
    [Arguments]     ${campaign_name}    ${campaign_code}      ${han_muc_tien}     ${%_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo %        ${campaign_name}    ${han_muc_tien}     ${%_giam_gia}     ${campaign_code}

Tạo đơn đặt hàng với gian hàng áp dụng gộp khuyến mại giảm giá % + giảm giá VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang_1}
    ...      ${ma_hh_tang_2}     ${so_luong_hh_tang_2}     ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo đơn đặt hàng mobile gộp giảm giá hàng hóa cho đơn đặt hàng theo VNĐ và %
    ...      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang_1}
    ...      ${ma_hh_tang_2}     ${so_luong_hh_tang_2}     ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn đặt hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua %
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
    ${resp}    Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua %
     ...   ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa nhân đôi theo số lượng mua VNĐ
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}        ${promotion_code}
    ${resp}    Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua VNĐ
     ...   ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}        ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn hàng có CTKM mua hàng tặng hàng theo nhóm hàng hóa với số lượng hàng tặng nhỏ hơn yêu cầu
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
    ${resp}    Tạo đơn hàng có KM hàng hóa mua hàng tặng hàng theo nhóm hàng hóa có số lượng hàng tặng nhỏ hơn yêu cầu
     ...   ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}     ${so_luong_hh_tang}      ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn hàng có CTKM mua hàng tặng hàng theo nhóm hàng hóa
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}    ${ma_hh_tang_2}       ${promotion_code}
    ${resp}    Tạo đơn hàng có KM hàng hóa mua hàng tặng hàng theo nhóm hàng hóa
    ...   ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang_1}    ${ma_hh_tang_2}       ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra chi tiết đơn hàng vừa tạo
    [Arguments]    ${ma_don_hang}    @{check_msg}
    wait until keyword succeeds      2x     ${retry_interval}     Kiểm tra đơn đặt hàng trong DS đơn    ${ma_don_hang}
    ${check}    Lấy chi tiết đơn đặt hàng      ${ma_don_hang}
    should contains    ${check.text}    @{check_msg}

Kiểm tra đơn đặt hàng trong DS đơn
    [Arguments]    ${ma_don_hang}
    ${resp}    Lấy danh sách đơn đặt hàng tại màn hình Đơn hàng
    should contain     ${resp.text }    ${ma_don_hang}
    [Return]    ${resp}

Tạo đơn hàng có CTKM mua hàng tặng hàng
    [Arguments]     ${page_id}       ${social_id}     ${ma_hh_mua}      ${so_luong_hh}    ${ma_hh_tang}    ${promotion_code_1}    ${promotion_code_2}
    ${resp}    Tạo đơn hàng có KM hàng hóa hàng tặng hàng và giảm giá hóa đơn theo VNĐ nhiều dòng
    ...    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${ma_hh_tang}    ${promotion_code_1}    ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn đặt hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    ${resp}     Tạo đơn đặt hàng mobile có KM đơn hàng theo hàng hóa VNĐ và KM mua hàng giảm giá hàng VNĐ
    ...     ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Tạo đơn đặt hàng với hàng hóa có nhiều dòng áp dụng khuyến mại hóa đơn VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}
    ${resp}     Tạo đơn hàng mobile áp dụng KM hóa đơn VNĐ với hàng hóa 2 dòng
    ...     ${page_id}      ${social_id}     ${ma_hh_mua_1}     ${so_luong_hh_1}    ${ma_hh_mua_2}     ${so_luong_hh_2}     ${promotion_code_1}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra chương trình khuyến mại mua hàng tặng hàng đã được tạo
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ma_hh_mua}     ${so_luong_hh_mua}     ${ma_hh_tang}     ${so_luong_hh_tang}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại hàng hóa mobile mua hàng tặng hàng     ${campaign_name}     ${ma_hh_mua}     ${so_luong_hh_mua}     ${ma_hh_tang}     ${so_luong_hh_tang}    ${campaign_code}

Tạo đơn hàng có giảm giá đơn hàng VNĐ 1 dòng
    [Arguments]     ${page_id}       ${social_id}     ${ma_hh_mua}     ${so_luong_hh}     ${promotion_code}
    ${resp}    Tạo đơn hàng thường thuộc CTKM giảm giá VNĐ 1 dòng    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    set test variable        ${ma_don_hang}      ${resp.json()['Code']}

Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}

Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh
    [Arguments]     ${campaign_name}      ${campaign_code}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng     ${campaign_name}    ${campaign_code}

Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo vnđ
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ten_nhom_hang}    ${so_tien_gg}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm VNĐ     ${campaign_name}     ${ten_nhom_hang}    ${so_tien_gg}    ${campaign_code}

Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ten_nhom_hang}    ${%_gg}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm %     ${campaign_name}     ${ten_nhom_hang}    ${%_gg}    ${campaign_code}

Kiểm tra tồn tại CTKM giảm % giá bán theo số lượng mua
    [Arguments]    ${campaign_name}    ${so_luong_sp}      ${%_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                    ${campaign_name}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại giảm % giá bán theo số lượng mua        ${campaign_name}    ${so_luong_sp}      ${%_giam_gia}

Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua
    [Arguments]    ${campaign_name}    ${so_luong_mua}      ${so_tien_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                    ${campaign_name}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'        Tạo chương trình khuyến mại giảm tiền theo số lượng mua        ${campaign_name}    ${so_luong_mua}      ${so_tien_giam_gia}

Kiểm tra tồn tại CTKM có giá bán khuyến mại theo giá lượng mua
    [Arguments]    ${campaign_name}     ${campaign_code}     ${so_luong_mua}      ${gia_sp_sau_km}
    ${resp}    Lấy thông tin chương trình khuyến mại                    ${campaign_name}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'        Tạo CTKM có giá bán khuyến mại theo giá lượng mua   ${campaign_name}     ${campaign_code}     ${so_luong_mua}      ${gia_sp_sau_km}

Login qua API
    Get BearerToken as suite variable    admin