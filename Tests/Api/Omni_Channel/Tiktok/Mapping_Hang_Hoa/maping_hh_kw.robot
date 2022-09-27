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
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN    @{list_check}
        FOR     ${j}    IN RANGE      ${retry}
            ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}       ${i}
            ${check}    RUN KEYWORD AND RETURN STATUS     should contain              ${resp.text}         KvProductSku":"${sku_sp_san}"
            exit for loop if     ${check}
            run keyword if     '${j}'=='${retry_1}'    FAIL     Chưa liên kết hh ${i}
            sleep     ${retry_interval}
        END
    END

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}    # có thể thay bằng tên sp
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}       ${sku_sp_san}
    @{list_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_sp_san}')].ItemId
    FOR     ${i}    IN    @{list_item_id}
        ${res}    API GET thông tin hàng hóa trên sàn tiktok      ${tiktok_shop}      ${sku_sp_san}
        ${kv_pr_sku}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_sp_san}')].KvProductSku
        ${kv_pr_sku}     set variable if     ${kv_pr_sku}     no_mapping      0
        run keyword if    '${kv_pr_sku}'=='0'     Xóa mapping hàng hóa trên sàn tiktok    ${shopee_shop}      ${sku_sp_san}    ${i}
    END

Tạo biến hàng hóa cho sp trùng sku và sp KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}
    set test variable     ${sku_hh_san}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${ten_hh_san}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemName
    ${length}    get length     ${ten_hh_san}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${ten_hh_san_${i}}     ${ten_hh_san}[${i}]
    END
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}