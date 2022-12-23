*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_shopee.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv}         autoaddproductshopee
*** Test Cases ***
Kiểm tra đăng bán sản phẩm lên sàn với hàng không có phân loại ở KV
    [Tags]   1111   shopee   dev   system   api   order
    Đăng bán sản phẩm lên sàn với hàng không có phân loại
    Kiểm tra thông tin hàng hóa shopee đăng bán
    Kiểm tra hàng hóa trong danh sách đăng bán
    [Teardown]     Xóa hàng hóa trên shopee       ${item_id}

Kiểm tra đăng bán sản phẩm lên sàn với hàng không có phân loại ở KV
    [Tags]   1111   shopee   dev   system   api   order
    Đăng bán sản phẩm lên sàn với hàng phân loại
    Kiểm tra thông tin hàng hóa phân loại đăng bán trên Shopee
    Kiểm tra hàng hóa trong danh sách đăng bán
    [Teardown]     Xóa hàng hóa trên shopee       ${item_id}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn             shopee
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

Đăng bán sản phẩm lên sàn với hàng phân loại
    ${sku_shopee}           generate random string     25     [LETTERS][NUMBERS]
    ${ten_sp}               generate random string     25     [LETTERS][NUMBERS]
    ${description}          generate random string     100    [LETTERS][NUMBERS]
    ${ton_sp_1}             generate random string     3      123456789
    ${ton_sp_2}             generate random string     3      123456789
    ${gia_sp_1}             generate random string     6      123456789
    ${gia_sp_2}             generate random string     6      123456789
    ${list_ton}             create list                ${ton_sp_1}       ${ton_sp_2}
    ${list_gia}             create list                ${gia_sp_1}       ${gia_sp_2}
    ${list_option}          create list                Chiếc             Hộp
    set test variable       ${sku_shopee}       ${sku_shopee}
    set test variable       ${ten_sp}           ${ten_sp}
    set test variable       ${description}      ${description}
    set test variable       ${list_gia}         ${list_gia}
    set test variable       ${list_ton}         ${list_ton}
    set test variable       ${list_option}      ${list_option}
    set test variable       ${category_id}      101674
    ${resp}     Đăng bán sản phẩm lên sàn Shopee với hàng phân loại    ${sku_shopee}   ${ten_sp}   ${description}    ${list_option}   ${list_gia}   ${list_ton}
    set test variable       ${item_id}          ${resp.json()['channelProducts'][0]['response']['itemId']}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sku}
    ${resp}         Lấy thông tin hàng hóa sàn shopee tại KV      ${shopee_shop}    ${ma_sku}
    set test variable       ${item_id}      ${resp.json()['Data'][0]['ItemId']}

Kiểm tra thông tin hàng hóa shopee đăng bán
    ${resp_info}     wait until keyword succeeds        ${retry}x    ${retry_interval}       Lấy thông tin item basic của 1 sản phẩm trên Shopee
    should be equal as strings     101674               ${resp_info.json()['response']['item_list'][0]['category_id']}
    should be equal as strings     ${ten_sp}            ${resp_info.json()['response']['item_list'][0]['item_name']}
    should be equal as strings     ${description}       ${resp_info.json()['response']['item_list'][0]['description']}
    should be equal as strings     ${category_id}       ${resp_info.json()['response']['item_list'][0]['category_id']}
    should be equal as strings     ${sku_shopee}        ${resp_info.json()['response']['item_list'][0]['item_sku']}
    should be equal as strings     ${gia}               ${resp_info.json()['response']['item_list'][0]['price_info'][0]['original_price']}
    should be equal as strings     ${ton}               ${resp_info.json()['response']['item_list'][0]['stock_info_v2']['summary_info']['total_available_stock']}

Kiểm tra thông tin hàng hóa phân loại đăng bán trên Shopee
    ${resp_info}     Get item information via shopee api      ${item_id}
    ${resp_model}    wait until keyword succeeds        ${retry}x    ${retry_interval}       Lấy thông tin item model của 1 sản phẩm trên Shopee
    should be equal as strings     101674               ${resp_info.json()['response']['item_list'][0]['category_id']}
    should be equal as strings     ${ten_sp}            ${resp_info.json()['response']['item_list'][0]['item_name']}
    should be equal as strings     ${description}       ${resp_info.json()['response']['item_list'][0]['description']}
    should be equal as strings     ${category_id}       ${resp_info.json()['response']['item_list'][0]['category_id']}
    ${list_sku}     Get Value From Json                 ${resp_model.json()}     $..model_sku
    should contain                 ${list_sku}          ${sku_shopee}-0
    should contain                 ${list_sku}          ${sku_shopee}-1
    ${gia_sp_0}     Get Value From Json                 ${resp_model.json()}     $..model[?(@.model_sku=~'${sku_shopee}-0')].price_info[0].current_price
    should be equal as strings     ${gia_sp_0}[0]       ${list_gia}[0]
    ${gia_sp_1}     Get Value From Json                 ${resp_model.json()}     $..model[?(@.model_sku=~'${sku_shopee}-1')].price_info[0].current_price
    should be equal as strings     ${gia_sp_1}[0]       ${list_gia}[1]
    ${ton_sp_0}     Get Value From Json                 ${resp_model.json()}     $..model[?(@.model_sku=~'${sku_shopee}-0')].stock_info_v2..total_available_stock
    should be equal as strings     ${ton_sp_0}[0]       ${list_ton}[0]
    ${ton_sp_1}     Get Value From Json                 ${resp_model.json()}     $..model[?(@.model_sku=~'${sku_shopee}-1')].stock_info_v2..total_available_stock
    should be equal as strings     ${ton_sp_1}[0]       ${list_ton}[1]

Lấy thông tin item model của 1 sản phẩm trên Shopee
    ${resp_model}    Get item model list via shopee api      ${item_id}
    log    ${resp_model.json()['response']['model'][0]['model_sku']}
    [Return]    ${resp_model}

Lấy thông tin item basic của 1 sản phẩm trên Shopee
    ${resp}    Get item information via shopee api      ${item_id}
    log    ${resp.json()['response']['item_list'][0]['price_info'][0]['original_price']}
    [Return]    ${resp}

Kiểm tra hàng hóa trong danh sách đăng bán
    ${response}     Lấy danh sách đăng bán sản phẩm của sàn Shopee      ${ten_sp}
    should be equal as strings      ${ten_sp}                       ${response.json()['data'][0]['itemName']}
    should be equal as strings      ${shopee_api_shop_id}           ${response.json()['data'][0]['shopId']}
    should be equal as strings      SUCCESS                         ${response.json()['data'][0]['status']}