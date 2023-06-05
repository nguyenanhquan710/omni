*** Settings ***
Resource                ../../../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource                ../../../../../Api/import.robot
Resource                ../../../../../Common/Lib/common_keywords.robot
Resource                ../../../../../Api/Mobile_Pro/khuyen_mai_hoa_don.robot

*** Variables ***
*** Keywords ***
Tạo hóa đơn được tặng điểm theo điểm cộng + % cho hàng hóa thường
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile được tặng điểm theo điểm cộng + % cho hàng hóa thường    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn Áp dụng gộp CTKM giá bán theo số lượng mua + CTKM tích điểm
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile Áp dụng gộp CTKM giá bán theo số lượng mua + CTKM tích điểm    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn Áp dụng gộp CTKM tặng hàng + CTKM tích điểm
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_hh_km}     ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile Áp dụng gộp CTKM tặng hàng + CTKM tích điểm    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}
    ...    ${ma_hh_km}     ${so_luong_hh_km}     ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn áp dụng gộp CTKM hóa đơn giảm giá hàng + CTKM tích điểm
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_tang}     ${so_luong_hh_tang}     ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile Áp dụng gộp CTKM hóa đơn giảm giá hàng + CTKM tích điểm    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}
    ...    ${ma_hh_tang}     ${so_luong_hh_tang}    ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng
    [Arguments]    ${ma_hh_kv}     ${so_luong_ban}      ${ma_khuyen_mai_tich_diem}
    ${pr_inf}     get product kv info thr api     ${ma_hh_kv}
    ${reward_point}    set variable     ${pr_inf.json()['Data'][1]['RewardPoint']}
    ${resp}     Lấy thông tin chương trình khuyến mại     ${ma_khuyen_mai_tich_diem}
    ${diem_thuong}    set variable    ${resp.json()['Data'][0]['SalePromotions'][0]['GiftPoint']}
    ${diem_tich_diem}    evaluate     ${reward_point}*${so_luong_ban} +${diem_thuong}
    set test variable    ${diem_tich_diem}    ${diem_tich_diem}

Tính điểm tích điểm theo % cho hàng hóa sau khi bán hàng
    [Arguments]    ${ma_hh_kv}     ${so_luong_ban}      ${ma_khuyen_mai_tich_diem}
    ${pr_inf}     get product kv info thr api     ${ma_hh_kv}
    ${reward_point}    set variable     ${pr_inf.json()['Data'][1]['RewardPoint']}
    ${resp}     Lấy thông tin chương trình khuyến mại     ${ma_khuyen_mai_tich_diem}
    ${GiftPointRatio}    set variable    ${resp.json()['Data'][0]['SalePromotions'][0]['GiftPointRatio']}
    ${diem_thuong}     evaluate    (${GiftPointRatio}*${reward_point}*${so_luong_ban}//100)
    ${diem_tich_diem}    evaluate     ${reward_point}*${so_luong_ban} +${diem_thuong}
    set test variable    ${diem_tich_diem}    ${diem_tich_diem}

Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng
    [Arguments]     ${page_id_facebook}    ${social_id}
    ${resp}    Lấy thông tin lịch sử tích điểm của khách hàng                      ${page_id_facebook}    ${social_id}
    set test variable    ${ls_tich_diem_1}      ${resp.json()['Data'][0]['Balance']}

So sánh lịch sử tích điểm sau khi tạo hóa đơn
    [Arguments]     ${page_id_facebook}     ${social_id}      ${ma_hoa_don}     ${ls_tich_diem_1}    ${diem_tich_diem}
    FOR    ${i}     IN RANGE    2
        ${resp}    Lấy thông tin lịch sử tích điểm của khách hàng                      ${page_id_facebook}    ${social_id}
        ${ls_tich_diem_2}    get value from json    ${resp.json()}     $..Data[?(@.DocumentCode=='${ma_hoa_don}')].Balance
        ${check}    ${ls_tich_diem_2}    run keyword and ignore error    set variable    ${ls_tich_diem_2}[0]
        exit for loop if    '${check}'=='PASS'
        sleep    5s
    END
    ${check1}    evaluate     ${ls_tich_diem_2}-${ls_tich_diem_1}
    should be equal     ${diem_tich_diem}     ${check1}

Tạo hóa đơn nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}       ${promotion_code}
    ${resp}    Tạo hóa đơn mobile nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}     ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn được tặng điểm cho hàng hóa thường
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}       ${promotion_code}
    ${resp}    Tạo hóa đơn mobile được tặng điểm cho hàng hóa thường     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}     ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn gộp KM hàng hóa Mua hàng giảm giá hàng và KM hóa đơn giảm giá hàng
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile gộp KM hàng hóa Mua hàng giảm giá hàng và KM hóa đơn giảm giá hàng      ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn gộp KM hóa đơn giảm giá hóa đơn + giảm giá hàng theo VNĐ
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile gộp KM hóa đơn giảm giá hóa đơn + KM hóa đơn giảm giá hàng theo VNĐ
    ...    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn gộp KM hóa đơn tặng hàng + KM hóa đơn giảm giá hàng
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile gộp KM hóa đơn tặng hàng + KM hóa đơn giảm giá hàng     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn áp dụng KM hóa đơn tặng nhiều hàng
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}      ${promotion_code}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hóa đơn tặng hai hàng hóa     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}      ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn gộp KM hàng hóa mua hàng tặng hàng + KM hóa đơn giảm giá hàng
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hàng hóa mua hàng tặng hàng + KM hóa đơn giảm giá hàng     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh
    [Arguments]     ${campaign_name}      ${campaign_code}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng     ${campaign_name}    ${campaign_code}

Tạo hóa đơn gộp CTKM hàng hóa VNĐ + KM hóa đơn giảm giá hàng VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá theo số lượng mua + KM hóa đơn giảm giá hàng theo VNĐ
    ...    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km}     ${so_luong_km}     ${promotion_code_1}    ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn gộp CTKM hóa đơn giảm giá hàng theo VNĐ + %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile áp dụng hai KM hóa đơn giảm giá hàng theo VNĐ + % khi tổng tiền thỏa mãn điều kiện    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn có KM hóa đơn với hh thường giảm giá hàng theo % khi tiền hàng lớn hơn điều kiện
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}  ${promotion_code}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hóa đơn giảm giá hàng hóa khi tổng tiền hàng thỏa mãn điều kiện    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}  ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện
    [Arguments]     ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${phan_tram_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo khuyến mại hóa đơn giảm giá hàng hóa theo phần trăm theo nhóm hàng hóa     ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${phan_tram_giam_gia}

Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện
    [Arguments]     ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${phan_tram_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo khuyến mại hóa đơn giảm giá hàng hóa theo VNĐ theo nhóm hàng hóa     ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${phan_tram_giam_gia}

Kiểm tra chương trình khuyến mại hóa đơn tặng hàng đã được tạo
    [Arguments]    ${campaign_name}    ${campaign_code}    ${han_muc_hoa_don}     ${so_luong_hang_tang}=1
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại hóa đơn tặng hàng    ${campaign_name}    ${campaign_code}    ${han_muc_hoa_don}    ${so_luong_hang_tang}

Tạo hóa đơn áp dụng KM hàng hóa thường mua hàng giảm giá theo %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}  ${promotion_code}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hàng hóa mua hàng giảm giá hàng theo %    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}  ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo vnđ
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ten_nhom_hang}    ${so_tien_gg}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm VNĐ     ${campaign_name}     ${ten_nhom_hang}    ${so_tien_gg}    ${campaign_code}

Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo %
    [Arguments]     ${campaign_name}     ${campaign_code}     ${ten_nhom_hang}    ${phan_tram_gg}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm %     ${campaign_name}     ${ten_nhom_hang}    ${phan_tram_gg}    ${campaign_code}

Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm
    [Arguments]     ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${phan_tram_diem_tang}    ${is_fixed_quantity}=False
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo CTKM hàng hóa mua hàng theo số lượng KM tặng thêm % tích điểm     ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${phan_tram_diem_tang}     is_fixed_quantity=${is_fixed_quantity}

Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm
    [Arguments]      ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${diem_tang}    ${is_fixed_quantity}=False
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo CTKM hàng hóa mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm      ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${diem_tang}    is_fixed_quantity=${is_fixed_quantity}

Tạo hóa đơn áp dụng gộp 2 KM hàng hóa thường mua hàng giảm giá hàng khác theo VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile áp dụng hai KM hàng hóa mua hàng giảm giá hàng theo VNĐ    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn áp dụng gộp 2 KM hàng hóa thường mua hàng giảm giá hàng theo VNĐ + %
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn mobile áp dụng hai KM hàng hóa mua hàng giảm giá hàng theo VNĐ + %    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}      ${ma_hh_km_1}     ${so_luong_km_1}
    ...     ${ma_hh_km_2}     ${so_luong_km_2}       ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn hh thường áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá bán VNĐ theo số lượng mua cho hàng thường
    ...     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo hóa đơn lodate giảm giá % theo số lượng mua
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code}
    ${resp}      Tạo hóa đơn mobile áp dụng KM mua hàng lodate được giảm giá % theo số lượng mua
    ...     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn lodate áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}
    ${resp}    Tạo hóa đơn mobile áp dụng KM hàng hóa giảm giá bán VNĐ theo số lượng mua cho hàng lodate
    ...     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}         ${promotion_code_1}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua theo %
    [Arguments]     ${campaign_name}    ${so_luong_sp}      ${%_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_name}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại giảm % giá bán theo số lượng mua     ${campaign_name}    ${so_luong_sp}      ${%_giam_gia}

Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua
    [Arguments]    ${campaign_name}    ${so_luong_mua}      ${so_tien_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                    ${campaign_name}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'        Tạo chương trình khuyến mại giảm tiền theo số lượng mua        ${campaign_name}    ${so_luong_mua}      ${so_tien_giam_gia}

Kiểm tra CTKM giảm giá % theo số lượng mua đã được tạo
    [Arguments]    ${campaign_name}    ${campaign_code}     ${ma_hh_giam_gia}      ${so_luong_hh1}      ${giam_gia_1}    ${so_luong_hh2}     ${giam_gia_2}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng hóa theo số lượng mua
    ...    ${campaign_name}     ${ma_hh_giam_gia}      ${so_luong_hh1}      ${giam_gia_1}    ${so_luong_hh2}     ${giam_gia_2}     ${campaign_code}

Tạo hóa đơn gộp KM hàng hóa và KM hóa đơn 1 dòng
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua_1}       ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    ${resp}    Tạo hóa đơn gộp khuyến mại hàng hóa và hóa đơn 1 dòng           ${page_id}      ${social_id}     ${ma_hh_mua_1}       ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn với chương trình khuyến mại gộp VNĐ và VNĐ
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn gộp hai chương trình khuyến mại VNĐ VÀ VNĐ    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn với chương trình khuyến mại gộp % và VNĐ
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
    ${resp}    Tạo hóa đơn áp dụng gộp 2 chương trình khuyến mại hóa đơn % và VNĐ    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code_1}     ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn hàng 2 dòng giảm giá theo %
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code}
    ${resp}    Tạo hóa đơn với CTKM giảm giá hóa đơn theo % với hh thường 2 dòng          ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn hàng 2 dòng và gộp 2 giảm giá hóa đơn theo %
    [Arguments]     ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    ${resp}    Tạo hóa đơn với 2 CTKM giảm giá hóa đơn theo % với hh thường 2 dòng          ${page_id}      ${social_id}     ${ma_hh_mua_1}    ${ma_hh_mua_2}     ${so_luong_hh}    ${promotion_code_1}    ${promotion_code_2}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Tạo đơn hàng mua trên 100000 VNĐ giảm giá 5000 VNĐ
    [Arguments]    ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    ${resp}    Tạo hóa đơn với CTKM giảm giá hóa đơn theo VNĐ          ${page_id}      ${social_id}     ${ma_hh_mua}     ${so_luong_hh}    ${promotion_code}
    set test variable        ${ma_hoa_don}      ${resp.json()['Code']}

Kiểm tra đơn hàng trong DS hóa đơn
    [Arguments]    ${ma_hoa_don}
    ${resp}    Lấy danh sách hóa đơn trong DS đơn hàng
    should contain     ${resp.text }    ${ma_hoa_don}
    [Return]    ${resp}

Kiểm tra chi tiết hóa đơn vừa tạo
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    wait until keyword succeeds      2x     ${retry_interval}     Kiểm tra đơn hàng trong DS hóa đơn     ${ma_hoa_don}
    ${check}    Lấy chi tiết hóa đơn     ${ma_hoa_don}
    should contains    ${check.text}    @{check_msg}

Login qua API
    Get BearerToken as suite variable    admin

Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo
    [Arguments]     ${campaign_name}      ${campaign_code}     ${han_muc_tien}     ${gia_giam_vnd}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}

Kiểm tra chương trình khuyến mại giảm giá % đã được tạo
    [Arguments]     ${campaign_name}    ${campaign_code}      ${han_muc_tien}     ${%_giam_gia}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo %        ${campaign_name}    ${han_muc_tien}     ${%_giam_gia}     ${campaign_code}

Kiểm tra chương trình khuyến mại giảm giá hàng hóa theo VNĐ đã được tạo
    [Arguments]     ${campaign_name}    ${campaign_code}     ${han_muc_tien}     ${ma_hh_mua}     ${product_discount}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hàng hóa theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${ma_hh_mua}     ${product_discount}    ${campaign_code}

Kiểm tra chương trình khuyến mại giảm giá hàng hóa VNĐ
    [Arguments]     ${campaign_name}    ${campaign_code}     ${han_muc_tien}     ${ma_hh_mua}     ${product_discount}
    ${resp}    Lấy thông tin chương trình khuyến mại                               ${campaign_code}
    ${check}    run keyword and return status        should match regexp    ${resp.text}     "Id":\\d+
    run keyword if     '${check}'=='False'    Tạo chương trình khuyến mại mobile giảm giá hàng hóa theo VNĐ        ${campaign_name}    ${han_muc_tien}     ${ma_hh_mua}     ${product_discount}    ${campaign_code}

