*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa
    [Arguments]     ${ma_hh_kv}    @{check_msg}
    ${resp}    Lấy thông tin liên kết kênh bán tại danh mục hàng hóa     ${ma_hh_kv}
    should contains     ${resp.text}    @{check_msg}

Check liên kết 1 - N giữa SP sàn và KV
    [Arguments]     ${sku_sp_san}    @{list_check}
    FOR    ${i}    IN    @{list_check}
        FOR     ${j}    IN RANGE      ${retry}
            ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}       ${i}
            ${check}    RUN KEYWORD AND RETURN STATUS     should contain              ${resp.text}         KvProductSku":"${sku_sp_san}"
            exit for loop if     ${check}
            sleep     ${retry_interval}
        END

    END

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    @{sku_sp_san}    # có thể thay bằng tên sp
    FOR     ${i}    IN    @{sku_sp_san}
        ${res}    API GET thông tin hàng hóa trên sàn tiktok      ${tiktok_shop}       ${i}
        ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
        run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok    ${shopee_shop}    ${i}
    END

Tạo biến hàng hóa cho ba sp trùng sku và sp KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}
    set test variable     ${sku_hh_san}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${ten_hh_san_1}     ${ten_hh_san}[0]
    set test variable     ${ten_hh_san_2}     ${ten_hh_san}[1]
#    set test variable     ${ten_hh_san_3}     ${ten_hh_san}[2]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}