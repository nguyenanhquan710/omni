*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot
Resource           ../../../Api/api_don_hang_facebook_pos.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot

*** Variables ***
${ma_hh_lodate_7}               18716ld0001
${ten_hh_lodate_7}              18716 hóa đơn lodate hàng mua 0001
${ma_hh_lodate_3}               18737lodateud29
${ten_hh_lodate_3}              18737 lodate hàng hóa lô 344jd
${ma_hh_lodate_4}               18737lodate3394cc
${ten_hh_lodate_4}              18737 lodate hàng hóa lô thứ 2d hjsj
${page_fb_1}                    Thời trang công sở
${page_fb_2}                    U là trời.
${product_code_fbpos}           AutoFBPosProduct
${page_fb_3}                    Page xteam test bussiness
${campaign_name_18749}          KM hàng hóa lodate
${campaign_code_18749}          KM00018749
${social_id}                    4121865921197502
${page_id}                      101837475110575
${ma_hh_lodate_1}               18749ATYDFBPOS
${ten_hh_lodate_1}              18749 hàng lo date mua fb-pos-api
${ma_hh_lodate_2}               187490000FBPOS
${ten_hh_lodate_2}              18749 hàng lo date Khuyến mại fb-pos-api
${ma_hh_lodate_5}               18736lodate1111
${ten_hh_lodate_5}              18736 hóa đơn lodate hàng mua 1111
${ma_hh_lodate_6}               18736lodate2222
${ten_hh_lodate_6}              18736 hóa đơn lodate hàng tặng 2222
*** Keywords ***
Kiểm tra chương trình khuyến mãi KOL-18716 hợp lệ
    [Arguments]    ${campaign_name}    ${campaign_code}
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check1}    run keyword and return status     should match regexp    ${res.text}     "Id":\\d+
    run keyword if    '${check1}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng hóa theo số lượng mua
    ...    ${campaign_name}          ${ma_hh_lodate_7}     2     10    3     20    ${campaign_code}
    ##check thời gian khuyến mại
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check_enddate}      get regexp matches    ${res.text}        "EndDate":"(\\d{4}.\\d{2}.\\d{2})     1
    ${endday}    convert date    	${check_enddate}[0]	    epoch
    ${current_date}    get current date    result_format=%Y-%m-%d
    ${current_date}     convert date    ${current_date}    epoch
    ${check2}    run keyword and return status     should be true     ${endday}>${current_date}
    run keyword if    '${check2}'=='False'    Xóa chương trình khuyến mại     ${campaign_code}
    run keyword if    '${check2}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng hóa theo số lượng mua
    ...   ${campaign_name}          ${ma_hh_lodate_7}     2     10    3     20    ${campaign_code}

Kiểm tra chương trình khuyến mãi KOL-18736 hợp lệ
    [Arguments]    ${campaign_name}    ${campaign_code}
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check1}    run keyword and return status     should match regexp    ${res.text}     "Id":\\d+
    run keyword if    '${check1}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức tặng hàng      ${campaign_name}    ${ma_hh_lodate_6}    300000
        ...    1        400000    2      ${campaign_code}
    ##check thời gian khuyến mại
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check_enddate}      get regexp matches    ${res.text}        "EndDate":"(\\d{4}.\\d{2}.\\d{2})     1
    ${endday}    convert date    	${check_enddate}[0]	    epoch
    ${current_date}    get current date    result_format=%Y-%m-%d
    ${current_date}     convert date    ${current_date}    epoch
    ${check2}    run keyword and return status     should be true     ${endday}>${current_date}
    run keyword if    '${check2}'=='False'    Xóa chương trình khuyến mại     ${campaign_code}
    run keyword if    '${check2}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức tặng hàng KOL-18736       ${campaign_name}    ${ma_hh_lodate_6}    300000
        ...    1        400000    2      ${campaign_code}

Kiểm tra chương trình khuyến mãi KOL-18737 hợp lệ
    [Arguments]    ${campaign_name}    ${campaign_code}
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check1}    run keyword and return status     should match regexp    ${res.text}     "Id":\\d+
    run keyword if    '${check1}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng    ${campaign_name}    ${ten_hh_lodate_4}    100000    10       1
    ...     200000    20    2    ${campaign_code}
    ##check thời gian khuyến mại
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check_enddate}      get regexp matches    ${res.text}        "EndDate":"(\\d{4}.\\d{2}.\\d{2})     1
    ${endday}    convert date    	${check_enddate}[0]	    epoch
    ${current_date}    get current date    result_format=%Y-%m-%d
    ${current_date}     convert date    ${current_date}    epoch
    ${check2}    run keyword and return status     should be true     ${endday}>${current_date}
    run keyword if    '${check2}'=='False'    Xóa chương trình khuyến mại     ${campaign_code}
    run keyword if    '${check2}'=='False'    Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng    ${campaign_name}    ${ten_hh_lodate_4}    100000    10       1
    ...     200000    20    2    ${campaign_code}

Kiểm tra chương trình khuyến mãi KOL-18749 hợp lệ
    [Arguments]    ${campaign_name}    ${campaign_code}
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check1}    run keyword and return status     should match regexp    ${res.text}     "Id":\\d+
    run keyword if    '${check1}'=='False'    Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá hàng cho sp lodate
    ...    ${campaign_name}   ${ma_hh_lodate_1}    ${ma_hh_lodate_2}     2     10    ${campaign_code}
    ##check thời gian khuyến mại
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check_enddate}      get regexp matches    ${res.text}        "EndDate":"(\\d{4}.\\d{2}.\\d{2})     1
    ${endday}    convert date    	${check_enddate}[0]	    epoch
    ${current_date}    get current date    result_format=%Y-%m-%d
    ${current_date}     convert date    ${current_date}    epoch
    ${check2}    run keyword and return status     should be true     ${endday}>${current_date}
    run keyword if    '${check2}'=='False'    Xóa chương trình khuyến mại     ${campaign_code}
    run keyword if    '${check2}'=='False'    Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá hàng cho sp lodate
    ...    ${campaign_name}   ${ma_hh_lodate_1}    ${ma_hh_lodate_2}     2     10    ${campaign_code}

Tạo hóa đơn với chương trình khuyến mại KOL-18749
    [Arguments]     ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    ${resp}    Tạo hóa đơn CTKM theo hàng hóa hình thức mua hàng giảm giá hàng cho sp lodate    ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    set test variable      ${ma_hoa_don}    ${resp.json()['Code']}

Tạo hóa đơn với chương trình khuyến mại KOL-18737
    [Arguments]     ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    ${resp}    Tạo hóa đơn lodate với CTKM nhiều dòng giảm giá hàng khi mua hàng lô khác   ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}
    set test variable      ${ma_hoa_don}    ${resp.json()['Code']}

Tạo hóa đơn với chương trình khuyến mại KOL-18736
    [Arguments]     ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}    ${so_luong_dc_tang}
    ${resp}    Tạo hóa đơn lodate mua hàng tặng hàng lodate         ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}     ${ma_hh_giam_gia}    ${so_luong_hh}    ${so_luong_dc_tang}
    set test variable      ${ma_hoa_don}    ${resp.json()['Code']}

Tạo hóa đơn với chương trình khuyến mại KOL-18716
    [Arguments]      ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}      ${so_luong_hh}
    ${resp}    Tạo hóa đơn theo CTKM giảm giá theo số lượng mua Khàng lodate      ${social_id}     ${page_id}     ${ma_ct_km}    ${ma_hh_mua}      ${so_luong_hh}
    set test variable      ${ma_hoa_don}    ${resp.json()['Code']}

Kiểm tra thông tin hóa đơn
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    ${resp}    Lấy thông tin hóa đơn     ${ma_hoa_don}
    should contains    ${resp.text}     @{check_msg}

Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại
    [Arguments]    ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng      ${campaign_name}    ${campaign_code}     ${is_fixed_quantity}=false

Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại
    [Arguments]    ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng      ${campaign_name}    ${campaign_code}     ${is_fixed_quantity}

Kiểm tra chương trình khuyến mại theo hình thức mua 2 hàng lô A được giảm 10% 2 hàng lô B đã tồn tại
    [Arguments]    ${campaign_name}    ${campaign_code}=random
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại mua 2 hàng lô A được giảm 10% 2 hàng lô B      ${campaign_name}    ${campaign_code}

Kiểm tra chương trình khuyến mại giá bán theo số lượng mua đã tồn tại
    [Arguments]    ${campaign_name}    ${gia_sp_sau_km}=20000      ${gia_giam}=10000      ${campaign_code}=random
    ${response}    Lấy thông tin chương trình khuyến mại       ${campaign_name}
    ${total}     get value from json    ${response.json()}      $..Total
    ${check}      run keyword and return status     should be true      '${total}[0]'!='0'
    run keyword if    '${check}'=='False'    Tạo chương trình khuyến mại giá bán theo số lượng mua      ${campaign_name}    ${gia_sp_sau_km}     ${gia_giam}      ${campaign_code}