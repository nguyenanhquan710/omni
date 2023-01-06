*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_shopee.robot
*** Variables ***
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Đăng bán sản phẩm lên sàn với hàng không có phân loại
    ${sku_shopee}           generate random string     25     [LETTERS][NUMBERS]
    ${ten_sp}               generate random string     25     [LETTERS][NUMBERS]
    ${description}          generate random string     100    [LETTERS][NUMBERS]
    ${ton}                  generate random string     3      123456789
    ${gia}                  generate random string     6      123456789
    set test variable       ${sku_shopee}       ${sku_shopee}
    set test variable       ${ten_sp}           ${ten_sp}
    set test variable       ${description}      ${description}
    set test variable       ${gia}              ${gia}
    set test variable       ${ton}              ${ton}
    set test variable       ${category_id}      101674
    ${resp}     Đăng bán sản phẩm lên sàn Shopee với hàng không có phân loại    ${sku_shopee}   ${ten_sp}   ${description}  category_id=${category_id}   gia=${gia}  ton=${ton}
    set test variable       ${item_id}          ${resp.json()['channelProducts'][0]['response']['itemId']}
