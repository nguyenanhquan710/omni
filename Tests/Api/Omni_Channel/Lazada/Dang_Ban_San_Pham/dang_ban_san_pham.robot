*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_lazada.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Test Cases ***
[Lazada] Kiểm tra đăng bán sản phẩm lên sàn với hàng không có phân loại ở KV
    [Tags]   lazada  smoke    dev   live    system   api
    Đăng bán sản phẩm lên sàn với hàng không có phân loại
    Kiểm tra thông tin hàng hóa Lazada đăng bán
    Kiểm tra hàng hóa trong danh sách đăng bán
    [Teardown]    Xóa sản phẩm không phân loại vừa tạo

[Lazada] Kiểm tra đăng bán sản phẩm lên sàn với hàng phân loại ở KV
    [Tags]   lazada   smoke    dev   live    system   api
    Đăng bán sản phẩm lên sàn với hàng phân loại
    Kiểm tra thông tin hàng hóa phân loại đăng bán trên Lazada
    Kiểm tra hàng hóa trong danh sách đăng bán
    [Teardown]    Xóa sản phẩm phân loại vừa tạo

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API      ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa sản phẩm không phân loại vừa tạo
    ${response}     Get item information via lazada api     ${item_id}      ${sku_lzd}
    Xóa sản phẩm trên sàn Lazada    ${item_id}      ${response.json()['data']['skus'][0]['SkuId']}

Xóa sản phẩm phân loại vừa tạo
    ${response}     Get item information via lazada api     ${item_id}      ${sku_lzd}
    ${sku_id_list}    get value from json     ${response.json()}    $..SkuId
    FOR    ${sku_id}    IN     @{sku_id_list}
        Xóa sản phẩm trên sàn Lazada    ${item_id}      ${sku_id}
    END

Đăng bán sản phẩm lên sàn với hàng không có phân loại
    ${sku_lzd}              generate random string     25     [LETTERS][NUMBERS]
    ${ten_sp}               generate random string     25     [LETTERS][NUMBERS]
    ${description}          generate random string     100    [LETTERS][NUMBERS]
    ${ton}                  generate random string     3      123456789
    ${gia}                  generate random string     6      123456789
    set test variable       ${sku_lzd}          ${sku_lzd}
    set test variable       ${ten_sp}           ${ten_sp}
    set test variable       ${description}      ${description}
    set test variable       ${gia}              ${gia}
    set test variable       ${ton}              ${ton}
    set test variable       ${category_id}      4680
    ${resp}     Đăng bán sản phẩm lên sàn Lazada với hàng không có phân loại    ${sku_lzd}   ${ten_sp}   ${description}  category_id=${category_id}   gia=${gia}  ton=${ton}
    set test variable       ${item_id}          ${resp.json()['channelProducts'][0]['response']['itemId']}

Đăng bán sản phẩm lên sàn với hàng phân loại
    ${sku_lzd}              generate random string     25     [LETTERS][NUMBERS]
    ${ten_sp}               generate random string     25     [LETTERS][NUMBERS]
    ${description}          generate random string     100    [LETTERS][NUMBERS]
    ${ton_sp_1}             generate random string     3      123456789
    ${ton_sp_2}             generate random string     3      123456789
    ${gia_sp_1}             generate random string     6      123456789
    ${gia_sp_2}             generate random string     6      123456789
    ${list_ton}             create list                ${ton_sp_1}       ${ton_sp_2}
    ${list_gia}             create list                ${gia_sp_1}       ${gia_sp_2}
    ${list_option}          create list                Chiếc             Hộp
    set test variable       ${sku_lzd}          ${sku_lzd}
    set test variable       ${ten_sp}           ${ten_sp}
    set test variable       ${description}      ${description}
    set test variable       ${list_gia}         ${list_gia}
    set test variable       ${list_ton}         ${list_ton}
    set test variable       ${list_option}      ${list_option}
    set test variable       ${category_id}      4680
    ${resp}     Đăng bán sản phẩm lên sàn Lazada với hàng phân loại    ${sku_lzd}   ${ten_sp}   ${description}    ${list_option}   ${list_gia}   ${list_ton}
    set test variable       ${item_id}          ${resp.json()['channelProducts'][0]['response']['itemId']}

Kiểm tra thông tin hàng hóa Lazada đăng bán
    ${response}     Get item information via Lazada api         ${item_id}   ${sku_lzd}
    should be equal as strings    ${description}                ${response.json()['data']['attributes']['description']}
    should be equal as strings    ${ten_sp}                     ${response.json()['data']['attributes']['name']}
    should be equal as strings    ${sku_lzd}                    ${response.json()['data']['skus'][0]['SellerSku']}
    should be equal as strings    ${gia}.0                      ${response.json()['data']['skus'][0]['price']}
    should be equal as strings    ${ton}                        ${response.json()['data']['skus'][0]['quantity']}
    should be equal as strings    ${category_id}                ${response.json()['data']['primary_category']}

Kiểm tra thông tin hàng hóa phân loại đăng bán trên Lazada
    ${response}     Get item information via Lazada api         ${item_id}   ${sku_lzd}
    should be equal as strings    ${description}                ${response.json()['data']['attributes']['description']}
    should be equal as strings    ${ten_sp}                     ${response.json()['data']['attributes']['name']}
    ${list_sku}                   Get Value From Json           ${response.json()}     $..SellerSku
    should contain                ${list_sku}                   ${sku_lzd}-0
    should contain                ${list_sku}                   ${sku_lzd}-1
    ${gia_sp_0}                   Get Value From Json           ${response.json()}     $..skus[?(@.SellerSku=~'${sku_lzd}-0')].price
    ${gia_sp_1}                   Get Value From Json           ${response.json()}     $..skus[?(@.SellerSku=~'${sku_lzd}-1')].price
    ${ton_sp_0}                   Get Value From Json           ${response.json()}     $..skus[?(@.SellerSku=~'${sku_lzd}-0')].quantity
    ${ton_sp_1}                   Get Value From Json           ${response.json()}     $..skus[?(@.SellerSku=~'${sku_lzd}-1')].quantity
    should be equal as strings    ${gia_sp_0}[0]                ${list_gia}[0].0
    should be equal as strings    ${gia_sp_1}[0]                ${list_gia}[1].0
    should be equal as strings    ${ton_sp_0}[0]                ${list_ton}[0]
    should be equal as strings    ${ton_sp_1}[0]                ${list_ton}[1]
    should be equal as strings    ${category_id}                ${response.json()['data']['primary_category']}

Kiểm tra hàng hóa trong danh sách đăng bán
    ${response}     Lấy danh sách đăng bán sản phẩm của sàn         ${ten_sp}       1
    should be equal as strings      ${ten_sp}                       ${response.json()['data'][0]['itemName']}
    should be equal as strings      ${lazada_api_shop_id}           ${response.json()['data'][0]['shopId']}
    should be equal as strings      SUCCESS                         ${response.json()['data'][0]['status']}
