*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Ban_hang/ban_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Library            StringFormat
#Suite Setup            Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
*** Variables ***
${ten_kenh_ban}    Shopee
${ten_shop_1}    kiotviet_test2021
${ten_shop_2}    chưa có
${inventory_case2_spA_KV}    inventoryCase1 vở học sinh
${ma_hang_inventory_case2_spA_KV}    inventoryCase1111

*** Test Cases ***
Tạo_đơn_đặt_hàng_trên_KV_qua_Api
    [Documentation]  Tạo hàng hóa bên KV
    [Tags]           SPEH-case1
    #Tên shop shopee   Loại hh    Mã hh      Tên sp   Nhóm hàng   Giá bán    Tồn    Mã hh shopee
     Tạo đơn đặt hàng trên KV

Tạo_đơn_đặt_hàng_trên_KV_giao_diện
     [Documentation]
     Đi đến 'Hàng hoa danh mục'
    #{lấy ra 1 sản phẩm trên KV, chưa liên kết với hàng hoá trên sàn}
    ${list_ten_hang_hoa_KV}    ${list_ma_hang_hoa_KV}    Danh sách hàng hoá theo điều kiện trên trang danh mục    Tất cả
    Đi đến trang 'Bán hàng'
    Tạo đơn đặt hàng trên trang bán hàng    ${list_ten_hang_hoa_KV}[2]     3
    ${ma_don_hang}    Lấy mã phiếu đặt hàng trên popup xử lý đặt hàng
    #kiểm tra kết quả đặt hàng
    Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng    ${ma_don_hang}[0]    ${list_ten_hang_hoa_KV}[2]
    [Teardown]     run keyword and ignore error    Xoá đơn hàng đặt hàng trên KV    ${ma_don_hang}[0]

Tạo_hoá_đơn_trên_KV
    Đi đến 'Hàng hoa danh mục'
    #{lấy ra 1 sản phẩm trên KV, chưa liên kết với hàng hoá trên sàn}
    ${list_ten_hang_hoa_KV}    ${list_ma_hang_hoa_KV}    Danh sách hàng hoá theo điều kiện trên trang danh mục    Tất cả
    Đi đến trang 'Bán hàng'
    Tạo hoá đơn trên trang bán hàng    ${list_ten_hang_hoa_KV}[2]     3
Test
    ${BearerToken}    lấy BearerToken Trên Live    ${BRANCH_ID}    ${RETAILER_NAME}    ${USER_ADMIN}    ${USER_PASSWORD}
    Tạo đơn hàng trên KV bằng Api    ${BearerToken}    ${BRANCH_ID}    ${RETAILER_ID}    inventoryCase1111    inventoryCase1 vở học sinh
*** Keywords ***
Tạo đơn hàng trên KV bằng Api
    [Arguments]    ${BearerToken}    ${BRANCH_ID}    ${RETAILER_ID}    ${PRODUCT_CODE}    ${PRODUCT_NAME}
    ${url}     Catenate    https://api-sale.kiotviet.vn
    ${path}     Catenate    /api/orders
    ${headers}=    Create Dictionary    Authorization=${BearerToken}    branchid=1306000   retailer=xteamtestauto01   Content-Type=application/json
    ${body}    set variable    {"Order":{"BranchId":${BRANCH_ID},"RetailerId":${RETAILER_ID},"SoldById":1310980,"SoldBy":{"CreatedBy":0,"CreatedDate":"2021-10-14T10:48:47.010Z","Email":"sinhhoang261@gmail.com","GivenName":"Hoàng Thị Sinh","Id":1310980,"IsActive":true,"IsAdmin":true,"MobilePhone":"0374656378","Type":0,"UserName":"admin","isDeleted":false},"SaleChannelId":0,"SaleChannel":null,"Seller":{"CreatedBy":0,"CreatedDate":"2021-10-14T10:48:47.010Z","Email":"sinhhoang261@gmail.com","GivenName":"Hoàng Thị Sinh","Id":1310980,"IsActive":true,"IsAdmin":true,"MobilePhone":"0374656378","Type":0,"UserName":"admin","isDeleted":false},"Code":"Đặt hàng 1","OrderDetails":[{"BasePrice":12000,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","Price":12000,"ProductCode":"${PRODUCT_CODE}","ProductId":1003572433,"ProductName":"${PRODUCT_NAME}","ProductTradeMarkName":"auto","Quantity":1,"Uuid":"WN163765167499992wn","OriginPrice":12000,"ProductBatchExpireId":null,"Formulas":null}],"InvoiceOrderSurcharges":[],"Payments":[],"UsingCod":0,"Status":1,"Total":12000,"Extra":"","Surcharge":0,"Type":2,"Uuid":"WN163765168963320","addToAccount":"0","PayingAmount":0,"TotalBeforeDiscount":12000,"ProductDiscount":0,"CreatedBy":1310980,"InvoiceWarranties":[]}}
    Create Session    API    ${url}   verify=True
    ${resp1}=    Post Request    API   ${path}   data=${body}    headers=${headers}
    Log    ${resp1.json()}
    ${BearerToken}    SET VARIABLE    ${resp1.json()}
    Should Be Equal As Strings    ${resp1.status_code}    200


lấy BearerToken Trên Live
    [Arguments]    ${BRANCH_ID}    ${RETAILER_NAME}    ${USER_ADMIN}    ${USER_PASSWORD}
    ${url}     Catenate    https://api-sale.kiotviet.vn
    ${path}     Catenate    /api/auth/salelogin
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}   retailer=${RETAILER_NAME}   Content-Type=application/json
    ${body}    CREATE DICTIONARY    provider=credentials    UserName=${USER_ADMIN}    Password=${USER_PASSWORD}    UseTokenCookie=true
    ...    FingerPrintKey=none    LatestBranchId=${BRANCH_ID}
    Create Session    API    ${url}   verify=True
    ${resp1}=    Post Request    API   ${path}   data=${body}    headers=${headers}
    Log    ${resp1.json()}
    ${BearerToken}    SET VARIABLE    Bearer ${resp1.json()}[BearerToken]
    log    ${BearerToken}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${BearerToken}

Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa}
    Đi đến trang 'đặt hàng'
    ${res}    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    should contains     ${res}    ${ten_hang_hoa}
Tạo đơn đặt hàng trên KV
#    ${timestamp}=    get timestamp
    ${host}     Catenate    https://api-sale.kiotviet.vn
    ${path}     Catenate    /api/orders
    ${partner_id}   Catenate    100734
    ${partner_key}  Catenate    1e22f9756a2bc61b87ee3041be757e8c23bee112dae88be47dc00ad837530c55
#    ${body}        StringFormat.Format String   {{"item_id":{0},"shopid":{1},"partner_id":{2},"timestamp":{3}}}   992850  2962    ${partner_id}  ${timestamp}
    ${body}        StringFormat.Format String    {"Order":{"BranchId":1306000,"RetailerId":1139555,"SoldById":1310980,"SoldBy":{"CreatedBy":0,"CreatedDate":"2021-10-14T10:48:47.010Z","Email":"sinhhoang261@gmail.com","GivenName":"Hoàng Thị Sinh","Id":1310980,"IsActive":true,"IsAdmin":true,"MobilePhone":"0374656378","Type":0,"UserName":"admin","isDeleted":false},"SaleChannelId":0,"SaleChannel":null,"Seller":{"CreatedBy":0,"CreatedDate":"2021-10-14T10:48:47.010Z","Email":"sinhhoang261@gmail.com","GivenName":"Hoàng Thị Sinh","Id":1310980,"IsActive":true,"IsAdmin":true,"MobilePhone":"0374656378","Type":0,"UserName":"admin","isDeleted":false},"Code":"Đặt hàng 1","OrderDetails":[{"BasePrice":8000,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsRewardPoint":false,"Price":8000,"ProductBarcode":"8935047600246","ProductCode":"LZDMAPPHH4","ProductId":1005138890,"ProductName":"LZDMAPPHH4 ngay dep troi pass di","Quantity":1,"Uuid":"WN163755609736230wn","OriginPrice":20000,"ProductBatchExpireId":null,"Formulas":null}],"InvoiceOrderSurcharges":[],"Payments":[],"UsingCod":0,"Status":1,"Total":8000,"Extra":"{\"Amount\":0,\"Method\":{\"Id\":\"Cash\",\"Label\":\"Tiền mặt\"},\"ResetPromotion\":false}","Surcharge":0,"Type":2,"Uuid":"WN163755612173758","addToAccount":"0","PayingAmount":0,"TotalBeforeDiscount":8000,"ProductDiscount":0,"CreatedBy":1310980,"InvoiceWarranties":[]}}
#    ${sign}=    get signature    ${host}    ${path}    ${body}   ${partner_key}
    ${sign} =     set variable    eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6IndYYSJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMzEwOTgwLCJpYXQiOjE2MzY2OTk1NjUsImV4cCI6MTYzOTExODc2NSwicHJlZmVycmVkX3VzZXJuYW1lIjoiYWRtaW4iLCJyb2xlcyI6WyJVc2VyIl0sImt2c2VzIjoiZDM3OGJlNTZhNGUxNDE2ZGFlZDIyMjViZTA2NmIyMWYiLCJrdnVpZCI6MTMxMDk4MCwia3Z1dHlwZSI6MCwia3Z1bGltaXQiOiJGYWxzZSIsImt2dWFkbWluIjoiVHJ1ZSIsImt2dWFjdCI6IlRydWUiLCJrdnVsaW1pdHRyYW5zIjoiRmFsc2UiLCJrdnVzaG93c3VtIjoiVHJ1ZSIsImt2YmlkIjoxMzA2MDAwLCJrdnJpbmRpZCI6OSwia3ZyY29kZSI6Inh0ZWFtdGVzdGF1dG8wMSIsImt2cmlkIjoxMTM5NTU1LCJrdnVyaWQiOjExMzk1NTUsImt2cmdpZCI6MzYsInBlcm1zIjoiIn0.kR68ABzXMkGxo1iDbrc6y_9lJsX-mzcmgT1yAqBpwJC57-IswDNP_poLly90HCBn-gamxpf3EDCTjAQbtVY1UCCyA2ygmKj3-vHfPbrHx099w8_ZzW6rmbj3Sb9XGrlXk-RbOcUvV8gn1XWEvCXf08Pn7qS0Y8XyX8SRjmpA_tX0e8hy3jN7nrY_L8VN_dfs8XBbiS03_DvLpSfqE4d3mOc5pw_OT0ffhBzs3oYYyLSa-Sxs1LjXIttdnJuKHrIqdVAkXw5i2NJHvtcnUOiL2h16yWAjo2uBJgnWu-osurvJDfHECyPOoRQZB9-IaWBiGxdzkc56re7dOiCbAnsH6w
    ${headers}=    Create Dictionary    Authorization=${sign}   Cookie=ss-id=AS34zoEPPyuqtmD83euX; ss-pid=xz8yXsMpxubzAIhlZ9w5    branchid=13060000    retailer=xteamtestauto01    Content-Type=application/json
    Create Session    API    ${host}   verify=True
    ${resp1}=    Post Request    API   ${path}   data=${body}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    Should Be Equal As Strings    ${resp1.status_code}    200
    log    test
