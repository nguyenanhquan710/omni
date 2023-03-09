*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Facebook/api_chuong_trinh_khuyen_mai.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}

*** Variables ***
${page_fb_1}                Thời trang công sở
${page_fb_2}                U là trời.
${product_code_fbpos}       AutoFBPosProduct
${page_fb_3}                Page xteam test bussiness
${ma_hh_lodate_1}           18749ATYDFBPOS
${ten_hh_lodate_1}          18749 hàng lo date mua fb-pos-api
${ma_hh_lodate_2}           187490000FBPOS
${ten_hh_lodate_2}          18749 hàng lo date Khuyến mại fb-pos-api
*** Test Cases ***
Check Khuyến mại Mua hàng giảm giá hàng lô. Với hàng được tặng là 1 hàng hóa cụ thể
    [Tags]     KOL-18749     fb-pos-api      system      dev    live
#    Kiểm tra hàng hóa lodate KV đã được tạo         ${ma_hh_lodate_1}       ${ten_hh_lodate_1}      ten_lo=Lô A
#    Kiểm tra hàng hóa lodate KV đã được tạo         ${ma_hh_lodate_2}       ${ten_hh_lodate_2}      ten_lo=Lô A
#    ${sp1_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_lodate_1}
#    ${sp1_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_lodate_2}
    Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá cho hàng lodate
    ...    KM TC 18749    ${ma_hh_lodate_1}    ${ma_hh_lodate_2}     2     10    00000AA

hdjdjdk
    Xóa chương trình khuyến mại