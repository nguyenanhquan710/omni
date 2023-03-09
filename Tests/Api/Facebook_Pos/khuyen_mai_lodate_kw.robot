*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot

*** Variables ***
${page_fb_1}                Thời trang công sở
${page_fb_2}                U là trời.
${product_code_fbpos}       AutoFBPosProduct
${page_fb_3}                Page xteam test bussiness
${ma_hh_lodate_1}           18749ATYDFBPOS
${ten_hh_lodate_1}          18749 hàng lo date mua fb-pos-api
${ma_hh_lodate_2}           187490000FBPOS
${ten_hh_lodate_2}          18749 hàng lo date Khuyến mại fb-pos-api
*** Keywords ***
Kiểm tra chương trình khuyến mãi KOL-18749 hợp lệ
    [Arguments]    ${campaign_name}    ${campaign_code}
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check1}    run keyword and return status     should match regexp    ${res.text}     "Id":\\d+
    run keyword if    '${check1}'=='False'    Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá cho hàng lodate
    ...    ${campaign_name}   ${ma_hh_lodate_1}    ${ma_hh_lodate_2}     2     10    ${campaign_code}
    ##check thời gian khuyến mại
    ${res}    Lấy thông tin chương trình khuyến mại     ${campaign_name}
    ${check_enddate}      get regexp matches    ${res.text}        "EndDate":"(\\d{4}.\\d{2}.\\d{2})     1
    ${endday}    convert date    	${check_enddate}[0]	    epoch
    ${current_date}    get current date    result_format=%Y-%m-%d
    ${current_date}     convert date    ${current_date}    epoch
    ${check2}    run keyword and return status     should be true     ${endday}>${current_date}
    run keyword if    '${check2}'=='False'    Xóa chương trình khuyến mại     ${campaign_code}
    run keyword if    '${check2}'=='False'    Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá cho hàng lodate
    ...    ${campaign_name}   ${ma_hh_lodate_1}    ${ma_hh_lodate_2}     2     10    ${campaign_code}