*** Settings ***
Library           DateTime
Library           StringFormat
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../api_access.robot
Resource          ../api_hanghoa.robot
Resource          ../api_nhanvien.robot
Resource          ../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
*** Variables ***
*** Keywords ***
Tạo chương trình khuyến mại hóa đơn tặng hàng
    [Documentation]    KM này áp dụng tặng hàng cho Tất cả hh thuộc tất cả nhóm hàng
    [Arguments]     ${campaign_name}    ${campaign_code}    ${han_muc_hoa_don}     ${so_luong_hang_tang}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    ### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":2,"SalePromotions":[{"Uuid":"${uu_id}","Type":0,"PromotionType":2,"InvoiceValue":${han_muc_hoa_don},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":0,"ReceivedQuantity":${so_luong_hang_tang},"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","ReceivedProductIds":null,"ReceivedCategoryIds":"0","ReceivedEntity":{"Type":4,"conditionUuid":"${uu_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${uu_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại hàng hóa mobile mua hàng tặng hàng
    [Documentation]    ${is_fixed_quantity}=false Hàng giảm giá nhân theo SL mua.     ${is_fixed_quantity}=true   Hàng giảm giá không nhân theo SL mua.
    ...      Ví dụ: Mua 2 áo phông nữ được giảm giá cho 1 đôi tất  - Không nhân theo số lượng mua: nếu mua 4 áo phông vẫn giảm giá 1 đôi tất
    ...     - Nhân theo số lượng mua: nếu mua 4 áo phông sẽ được giảm giá cho 2 đôi tất
    ...     - Đây là ...     KM theo 1 hàng hóa cụ thể
    [Arguments]     ${campaign_name}     ${ma_hh_mua}     ${so_luong_hh_mua}     ${ma_hh_tang}     ${so_luong_hh_tang}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### data hàng hóa mua
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id_mua}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    #### data hàng hóa tặng
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_tang}
    ${ten_hh_tang}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_tang_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_tang}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id_tang}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'     KM${random}     ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":6,"SalePromotions":[{"Uuid":"${uu_id}","Type":1,"PromotionType":6,"InvoiceValue":0,"PrereqProductId":${hh_mua_id},"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":${so_luong_hh_mua},"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_tang_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong_hh_tang},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"PrereqProductCode":"${ma_hh_mua}","PrereqProductIds":"${hh_mua_id}","PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_mua_id},"Name":"${ma_hh_mua} - ${ten_hh_mua}","Code":"${ma_hh_mua}","Type":3,"Price":${gia_hh_mua},"MasterProductId":${hh_mua_id},"CategoryId":${category_id_mua},"Unit":"","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_mua_id}","HasRelated":false,"MasterProductIds":[${hh_mua_id}],"ProductCodes":"${ma_hh_mua}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_mua_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${uu_id}"},"PrereqProductCodes":"${ma_hh_mua}","MasterProductIds":[${hh_mua_id}],"CategoryIds":"","ReceivedProductCode":"${ma_hh_tang}","ReceivedProductIds":"${hh_tang_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_tang_id},"Name":"${ma_hh_tang} - ${ten_hh_tang}","Code":"${ma_hh_tang}","Type":3,"Price":${gia_hh_tang},"MasterProductId":${hh_tang_id},"CategoryId":${category_id_tang},"Unit":"","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_tang_id}","HasRelated":false,"MasterProductIds":[${hh_tang_id}],"ProductCodes":"${ma_hh_tang}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_tang_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${uu_id}"},"ReceivedProductCodes":"${ma_hh_tang}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"IsFixedQuantity": ${is_fixed_quantity},"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại mobile giảm giá hàng hóa theo VNĐ
    [Documentation]    hóa đơn có số tiền lớn hơn ${han_muc_tien} thì giảm giá ${%_giam_gia}
    [Arguments]     ${campaign_name}    ${han_muc_tien}     ${ma_hh_mua}     ${product_discount}    ${campaign_code}=random
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### data hàng hóa
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'     KM${random}     ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":3,"SalePromotions":[{"Uuid":"${uu_id}","Type":0,"PromotionType":3,"InvoiceValue":${han_muc_tien},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_mua_id},"ReceivedCategoryId":null,"ReceivedQuantity":1,"ReceivedApplySameKind":false,"ProductDiscount":${product_discount},"ProductDiscountRatio":null,"ProductDiscountType":"VND","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedProductCode":"${ma_hh_mua}","ReceivedProductIds":"${hh_mua_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_mua_id},"Name":"${ma_hh_mua} - ${ten_hh_mua}","Code":"${ma_hh_mua}","Type":3,"Price":${gia_hh_mua},"MasterProductId":${hh_mua_id},"CategoryId":${category_id},"Unit":"","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_mua_id}","HasRelated":false,"MasterProductIds":[${hh_mua_id}],"ProductCodes":"${ma_hh_mua}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_mua_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${uu_id}"},"ReceivedProductCodes":"${ma_hh_mua}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo %
    [Documentation]    hóa đơn có số tiền lớn hơn ${han_muc_tien} thì giảm giá ${%_giam_gia}
    [Arguments]     ${campaign_name}    ${han_muc_tien}     ${%_giam_gia}     ${campaign_code}=random
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'     KM${random}     ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":1,"SalePromotions":[{"Uuid":"${uu_id}","Type":0,"PromotionType":1,"InvoiceValue":${han_muc_tien},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":${%_giam_gia},"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":null,"ReceivedQuantity":null,"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại mobile giảm giá hóa đơn theo VNĐ
    [Documentation]    hóa đơn có số tiền lớn hơn ${han_muc_tien} thì giảm giá ${gia_giam_vnd}
    [Arguments]     ${campaign_name}    ${han_muc_tien}     ${gia_giam_vnd}     ${campaign_code}=random
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'     KM${random}     ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":1,"SalePromotions":[{"Uuid":"${uu_id}","Type":0,"PromotionType":1,"InvoiceValue":${han_muc_tien},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":${gia_giam_vnd},"DiscountRatio":null,"DiscountType":"VND","ReceivedProductId":null,"ReceivedCategoryId":null,"ReceivedQuantity":null,"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Lấy thông tin chương trình khuyến mại
    [Arguments]    ${key}    # ${key} là mã chương trình KM hoặc tên chương trình KM
    ${headers}     Create Dictionary    Authorization=${bearertoken}    accept=application/json, text/plain, /     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns?Includes=SalePromotions&%24inlinecount=allpages&%24top=15&%24filter=(IsActive+eq+1+and+(substringof(%27${key}%27%2CCode)+or+substringof(%27${key}%27%2CName)))
    ## delete request
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Xóa chương trình khuyến mại
    [Arguments]    ${key}    # ${key} là mã chương trình KM hoặc tên chương trình KM
    ${res}    lấy thông tin chương trình khuyến mại     ${key}
    ${id}    set variable     ${res.json()['Data'][0]['Id']}
    ### delete request
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns/${id}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     delete request    API    ${path}
    log    ${response.text}
    should contain    ${response.text}    Delete campaign successed
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại theo hàng hóa hình thức mua hàng giảm giá cho hàng lodate
    [Documentation]     ${so_luong} = Số lượng hh mua, Số lượng hàng giảm giá thì nhân theo số lượng mua.
    ...     ${discount_type}     = % hoặc VND
    [Arguments]     ${campaign_name}    ${ma_hh_mua}    ${ma_hh_giam_gia}    ${so_luong}     ${product_discount_ratio}    ${campaign_code}=random    ${discount_type}=%
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    #
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_mua}
    ${ten_hh_mua}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_mua_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_mua}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    #
    ${sp2_inf}    Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_giam_gia}    set variable     ${sp2_inf['Data'][0]['FullName']}
    ${hh_giam_gia_id}     set variable     ${sp2_inf['Data'][0]['Id']}
    ${gia_hh_giam_gia}      set variable     ${sp2_inf['Data'][0]['BasePrice']}
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":5,"SalePromotions":[{"Uuid":"${ui_id}","Type":1,"PromotionType":5,"InvoiceValue":0,"PrereqProductId":${hh_mua_id},"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":${so_luong},"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"${discount_type}","ReceivedProductId":${hh_giam_gia_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":${product_discount_ratio},"ProductDiscountType":"${discount_type}","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"PrereqProductCode":"${ma_hh_mua}","PrereqProductIds":"${hh_mua_id}","PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_mua_id},"Name":"${ten_hh_mua}","Code":"${ma_hh_mua}","Type":3,"Price":${gia_hh_mua},"MasterProductId":${hh_mua_id},"CategoryId":${category_id},"IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_mua_id}","HasRelated":false,"MasterProductIds":[${hh_mua_id}],"ProductCodes":"${ma_hh_mua}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_mua_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"PrereqProductCodes":"${ma_hh_mua}","MasterProductIds":[${hh_mua_id}],"CategoryIds":"","ReceivedProductCode":"${ma_hh_giam_gia}","ReceivedProductIds":"${hh_giam_gia_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_giam_gia_id},"Name":"${ten_hh_giam_gia}","Code":"${ma_hh_giam_gia}","Type":3,"Price":${gia_hh_giam_gia},"MasterProductId":${hh_giam_gia_id},"CategoryId":${category_id},"Unit":"${unit_lodate}","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_giam_gia_id}","HasRelated":false,"MasterProductIds":[${hh_giam_gia_id}],"ProductCodes":"${ma_hh_giam_gia}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_giam_gia_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"ReceivedProductCodes":"${ma_hh_giam_gia}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"IsFixedQuantity":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại theo hình thức mua hàng tặng hàng
    [Documentation]     ${is_fixed_quantity} = option "Hàng tặng không nhân theo số lượng mua", giá trị = true thì mua 10 vẫn tặng 1, giá trị = false thì mua 10 tặng 10
    ...     KM theo nhóm hàng hóa
    [Arguments]     ${campaign_name}    ${campaign_code}=random     ${is_fixed_quantity}=false
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'    KM${random}    ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    { "Campaign": { "Id": 0, "Name": "${campaign_name}", "IsActive": true, "ApplyMonths": "", "ApplyDates": "", "Weekday": "", "Hour": "", "IsGlobal": true, "ForAllUser": true, "ForAllCusGroup": true, "Type": 1, "PromotionType": 6, "SalePromotions": [ { "Uuid": "${uu_id}", "Type": 1, "PromotionType": 6, "InvoiceValue": 0, "PrereqProductId": null, "PrereqCategoryId": 0, "PrereqCategoryIds": "0", "PrereqQuantity": 1, "Discount": null, "DiscountRatio": null, "DiscountType": "%", "ReceivedProductId": null, "ReceivedCategoryId": 0, "ReceivedQuantity": 1, "ProductDiscount": null, "ProductDiscountRatio": null, "ProductDiscountType": "%", "ReceivedVoucherCampaignIds": null, "RetailerId": ${retailer_id}, "PrereqHirenchyCategoryStr": "sản phẩm bất kỳ trong mọi nhóm hàng", "PrereqProductIds": null, "PrereqEntity": { "Type": 4, "conditionUuid": "${uu_id}", "CategoryIds": "0", "HasVariants": false, "ProductIds": "", "MasterProductIds": [], "ProductCodes": "", "SubCategoryIds": [], "hasVariantsMasterProductIds": [], "Id": 0, "Name": "Tất cả nhóm hàng", "Uuid": "${uu_id}" }, "PrereqProductCodes": null, "MasterProductIds": null, "CategoryIds": null, "ReceivedHirenchyCategoryStr": "sản phẩm bất kỳ trong mọi nhóm hàng", "ReceivedProductIds": null, "ReceivedCategoryIds": "0", "ReceivedEntity": { "Type": 4, "conditionUuid": "${uu_id}", "CategoryIds": "0", "HasVariants": false, "ProductIds": "", "MasterProductIds": [], "ProductCodes": "", "SubCategoryIds": [], "hasVariantsMasterProductIds": [], "Id": 0, "Name": "Tất cả nhóm hàng", "Uuid": "${uu_id}" }, "ReceivedProductCodes": null } ], "StartDate": "${start_date}", "EndDate": "${end_date}", "BirthdayTimeType": 1, "LimitPromotionUsageType": 1, "RetailerId": ${retailer_id}, "InvoiceValueType": 1, "selectedBranch": [], "selectedBranchObj": [], "selectedUser": [], "selectedUserObj": [], "selectedCustomerGroup": [], "selectedCustomerGroupObj": [], "Code": "${campaign_code}", "HasTransactions": false, "IsFixedQuantity": ${is_fixed_quantity}, "CampaignBranches": [], "CampaignUsers": [], "CampainCustomerGroups": [] } }
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại mua 2 hàng lô A được giảm 10% 2 hàng lô B
    [Arguments]     ${campaign_name}    ${campaign_code}=random
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'    KM${random}       ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}     set variable    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":5,"SalePromotions":[{"Uuid":"${uu_id}","Type":1,"PromotionType":5,"InvoiceValue":0,"PrereqProductId":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqQuantity":2,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":0,"ReceivedQuantity":2,"ProductDiscount":null,"ProductDiscountRatio":10,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductIds":null,"PrereqEntity":{"Type":4,"conditionUuid":"${uu_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${uu_id}"},"PrereqProductCodes":null,"MasterProductIds":null,"CategoryIds":null,"PriceActionRule":null,"ReceivedHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","ReceivedProductIds":null,"ReceivedCategoryIds":"0","ReceivedEntity":{"Type":4,"conditionUuid":"${uu_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${uu_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}Z","EndDate":"${end_date}Z","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại giá bán theo số lượng mua
    [Documentation]    mua 2 hàng hóa A -> giảm còn 20k, mua 3 hàng hóa A -> giảm giá 20k
    [Arguments]     ${campaign_name}    ${gia_sp_sau_km}=20000      ${gia_giam}=10000      ${campaign_code}=random
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${random}     generate random string     6     0123456789
    ${campaign_code}     set variable if        '${campaign_code}'=='random'        KM${random}     ${campaign_code}
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":8,"SalePromotions":[{"PrereqProductId":null,"PrereqProductIds":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqEntity":{"Type":4,"conditionUuid":"","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":""},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":2,"ProductPrice":${gia_sp_sau_km},"ProductDiscount":null,"ProductDiscountRatio":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductCodes":null},{"PrereqProductId":null,"PrereqProductIds":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqEntity":{"Type":4,"conditionUuid":"","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":""},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":3,"ProductPrice":null,"ProductDiscount":${gia_giam},"ProductDiscountRatio":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductCodes":null}],"StartDate":"${start_date}Z","EndDate":"${end_date}Z","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại giảm % giá bán theo số lượng mua
    [Documentation]    mua x hàng hóa A -> giảm y%
    [Arguments]     ${campaign_name}    ${so_luong_sp}      ${%_giam_gia}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":8,"SalePromotions":[{"PrereqProductId":null,"PrereqProductIds":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqEntity":{"Type":4,"conditionUuid":"","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":""},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":${so_luong_sp},"ProductPrice":null,"ProductDiscount":null,"ProductDiscountRatio":${%_giam_gia},"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại giảm tiền theo số lượng mua
    [Documentation]    mua x hàng hóa A -> giảm y VNĐ
    [Arguments]     ${campaign_name}    ${so_luong_mua}      ${so_tien_giam_gia}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":8,"SalePromotions":[{"PrereqProductId":null,"PrereqProductIds":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqEntity":{"Type":4,"conditionUuid":"","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":""},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":${so_luong_mua},"ProductPrice":null,"ProductDiscount":${so_tien_giam_gia},"ProductDiscountRatio":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng
    [Documentation]    Tạo CTKM "KM1"    + hóa đơn từ 100k giảm giá 10% 1 hàng lô B      + hóa đơn từ 200k giảm giá 20% 2 hàng lô B
    [Arguments]    ${campaign_name}    ${ma_hh_giam_gia}    ${tien_hd_1}    ${phan_tram_gg_1}        ${so_luong_hh1}
    ...     ${tien_hd_2}    ${phan_tram_gg_2}     ${so_luong_hh2}    ${campaign_code}=random
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    #
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_gg}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_gg_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_gg}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":3,"SalePromotions":[{"Uuid":"${ui_id}64680","Type":0,"PromotionType":3,"InvoiceValue":${tien_hd_1},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_gg_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong_hh1},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":${phan_tram_gg_1},"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedProductCode":"${ma_hh_giam_gia}","ReceivedProductIds":"${hh_gg_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ma_hh_giam_gia} - ${ten_hh_gg}","Code":"${ma_hh_giam_gia}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"${unit_lodate}","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${ma_hh_giam_gia}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}64680"},"ReceivedProductCodes":"${ma_hh_giam_gia}"},{"Uuid":"${ui_id}5367","Type":0,"PromotionType":3,"InvoiceValue":${tien_hd_2},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_gg_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong_hh2},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":${phan_tram_gg_2},"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedProductCode":"${ma_hh_giam_gia}","ReceivedProductIds":"${hh_gg_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ma_hh_giam_gia} - ${ten_hh_gg}","Code":"${ma_hh_giam_gia}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"${unit_lodate}","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${ma_hh_giam_gia}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}5367"},"ReceivedProductCodes":"${ma_hh_giam_gia}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại hóa đơn theo hình thức tặng hàng
    [Documentation]    Tạo CTKM "KM1"    +  hóa đơn từ 300k tặng 1 hàng lô B      +  hóa đơn từ 400k tặng 2 hàng lô B    ${so_luong_hh2}= số lượng hàng đc tặng
    [Arguments]    ${campaign_name}    ${ma_hh_giam_gia}    ${tien_hd_1}       ${so_luong_hh1}      ${tien_hd_2}     ${so_luong_hh2}
    ...    ${campaign_code}=random
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    #
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_gg}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_gg_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_gg}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":2,"SalePromotions":[{"Uuid":"${ui_id}","Type":0,"PromotionType":2,"InvoiceValue":${tien_hd_1},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_gg_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong_hh1},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedProductCode":"${ma_hh_giam_gia}","ReceivedProductIds":"${hh_gg_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ma_hh_giam_gia} - ${ten_hh_gg}","Code":"${ma_hh_giam_gia}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"cái","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${ma_hh_giam_gia}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"ReceivedProductCodes":"${ma_hh_giam_gia}"},{"Uuid":"${ui_id}","Type":0,"PromotionType":2,"InvoiceValue":${tien_hd_2},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":${hh_gg_id},"ReceivedCategoryId":null,"ReceivedQuantity":${so_luong_hh2},"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedProductCode":"${ma_hh_giam_gia}","ReceivedProductIds":"${hh_gg_id}","ReceivedCategoryIds":null,"ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ma_hh_giam_gia} - ${ten_hh_gg}","Code":"${ma_hh_giam_gia}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"cái","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${ma_hh_giam_gia}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"ReceivedProductCodes":"${ma_hh_giam_gia}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại hóa đơn theo hình thức giảm giá hàng hóa theo số lượng mua
    [Documentation]    Tạo CTKM "KMx" có 2 lựa chọn   +  mua 2 hàng giảm giá 10%      +  mua 3 hàng giảm giá 30%    ${so_luong_hh2}= số lượng hàng đc mua
    ...     ${giam_gia_1}, ${giam_gia_2}    tính bằng %
    [Arguments]    ${campaign_name}    ${ma_hh_giam_gia}      ${so_luong_hh1}      ${giam_gia_1}    ${so_luong_hh2}     ${giam_gia_2}
    ...    ${campaign_code}=random
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    #
    ${sp1_inf}          Lấy thông tin hàng hóa KV    ${ma_hh_giam_gia}
    ${ten_hh_gg}       set variable     ${sp1_inf['Data'][0]['FullName']}
    ${hh_gg_id}        set variable     ${sp1_inf['Data'][0]['Id']}
    ${gia_hh_gg}       set variable     ${sp1_inf['Data'][0]['BasePrice']}
    ${category_id}      set variable     ${sp1_inf['Data'][0]['CategoryId']}
    ${unit_lodate}      set variable     ${sp1_inf['Data'][0]['UnitListStr']}
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":8,"SalePromotions":[{"PrereqProductId":${hh_gg_id},"PrereqProductIds":"${hh_gg_id}","PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ten_hh_gg}","Code":"${campaign_code}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"cái","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${campaign_code}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":${so_luong_hh1},"PrereqApplySameKind":false,"ProductPrice":null,"ProductDiscount":null,"ProductDiscountRatio":${giam_gia_1},"RetailerId":${retailer_id},"PrereqProductCodes":"${campaign_code}"},{"PrereqProductId":${hh_gg_id},"PrereqProductIds":"${hh_gg_id}","PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${hh_gg_id},"Name":"${ten_hh_gg}","Code":"${campaign_code}","Type":3,"Price":${gia_hh_gg},"MasterProductId":${hh_gg_id},"CategoryId":${category_id},"Unit":"${unit_lodate}","IsRewardPoint":false,"HasVariants":false,"ProductIds":"${hh_gg_id}","HasRelated":false,"MasterProductIds":[${hh_gg_id}],"ProductCodes":"${campaign_code}","ApplySameKind":false,"GiftIsBuyProduct":false,"CurrentProductSelected":${hh_gg_id},"isInit":false,"hasVariantsMasterProductIds":[],"CategoryIds":"","Uuid":"${ui_id}"},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":${so_luong_hh2},"PrereqApplySameKind":false,"ProductPrice":null,"ProductDiscount":null,"ProductDiscountRatio":${giam_gia_2},"RetailerId":${retailer_id},"PrereqProductCodes":"${campaign_code}"}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm VNĐ
    [Arguments]     ${campaign_name}     ${ten_nhom_hang}    ${so_tien_gg}    ${campaign_code}=random
    ${category_id}    get category id      ${ten_nhom_hang}
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":5,"SalePromotions":[{"Uuid":"${ui_id}","Type":1,"PromotionType":5,"InvoiceValue":0,"PrereqProductId":null,"PrereqCategoryId":${category_id},"PrereqCategoryIds":"${category_id}","PrereqQuantity":1,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":${category_id},"ReceivedQuantity":1,"ProductDiscount":${so_tien_gg},"ProductDiscountRatio":null,"ProductDiscountType":"VND","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":" ${ten_nhom_hang}","PrereqProductIds":null,"PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${category_id},"Name":"Nhóm:  ${ten_nhom_hang}","Code":"","Type":4,"LongName":" ${ten_nhom_hang}","SubCategoryIds":[${category_id}],"IsRewardPoint":true,"HasVariants":false,"ProductIds":"","HasRelated":true,"MasterProductIds":[null],"ProductCodes":"","CategoryIds":"${category_id}","hasVariantsMasterProductIds":[],"Uuid":"${ui_id}"},"PrereqProductCodes":null,"MasterProductIds":null,"CategoryIds":null,"ReceivedHirenchyCategoryStr":" ${ten_nhom_hang}","ReceivedProductIds":null,"ReceivedCategoryIds":"${category_id}","ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${category_id},"Name":"Nhóm:  ${ten_nhom_hang}","Code":"","Type":4,"LongName":" ${ten_nhom_hang}","SubCategoryIds":[${category_id}],"IsRewardPoint":true,"HasVariants":false,"ProductIds":"","HasRelated":true,"MasterProductIds":[null],"ProductCodes":"","CategoryIds":"${category_id}","hasVariantsMasterProductIds":[],"Uuid":"${ui_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo chương trình khuyến mại cho hàng hóa theo hình thức mua hàng giảm giá hàng hóa theo nhóm %
    [Arguments]     ${campaign_name}     ${ten_nhom_hang}    ${phan_tram_gg}    ${campaign_code}=random
    ${category_id}    get category id      ${ten_nhom_hang}
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json, text/plain, */*
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":5,"SalePromotions":[{"Uuid":"${ui_id}","Type":1,"PromotionType":5,"InvoiceValue":0,"PrereqProductId":null,"PrereqCategoryId":${category_id},"PrereqCategoryIds":"${category_id}","PrereqQuantity":1,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":${category_id},"ReceivedQuantity":1,"ProductDiscount":null,"ProductDiscountRatio":${phan_tram_gg},"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":" ${ten_nhom_hang}","PrereqProductIds":null,"PrereqEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${category_id},"Name":"Nhóm:  ${ten_nhom_hang}","Code":"","Type":4,"LongName":" ${ten_nhom_hang}","SubCategoryIds":[${category_id}],"IsRewardPoint":true,"HasVariants":false,"ProductIds":"","HasRelated":true,"MasterProductIds":[null],"ProductCodes":"","CategoryIds":"${category_id}","hasVariantsMasterProductIds":[],"Uuid":"${ui_id}"},"PrereqProductCodes":null,"MasterProductIds":null,"CategoryIds":null,"ReceivedHirenchyCategoryStr":" ${ten_nhom_hang}","ReceivedProductIds":null,"ReceivedCategoryIds":"${category_id}","ReceivedEntity":{"__type":"KiotViet.Web.Api.ProductAndGroup, KiotViet.Web.Api","Id":${category_id},"Name":"Nhóm:  ${ten_nhom_hang}","Code":"","Type":4,"LongName":" ${ten_nhom_hang}","SubCategoryIds":[${category_id}],"IsRewardPoint":true,"HasVariants":false,"ProductIds":"","HasRelated":true,"MasterProductIds":[null],"ProductCodes":"","CategoryIds":"${category_id}","hasVariantsMasterProductIds":[],"Uuid":"${ui_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo CTKM có giá bán khuyến mại theo giá lượng mua
    [Documentation]    mua x hàng hóa A -> giảm còn y VNĐ
    [Arguments]     ${campaign_name}     ${campaign_code}     ${so_luong_mua}      ${gia_sp_sau_km}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     360 days
    ${uu_id}    generate random string     18     [NUMBERS]
    ${body}    catenate    {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":8,"SalePromotions":[{"PrereqProductId":null,"PrereqProductIds":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqEntity":{"Type":4,"conditionUuid":"","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":""},"Type":1,"PromotionType":8,"InvoiceValue":0,"PrereqQuantity":${so_luong_mua},"ProductPrice":${gia_sp_sau_km},"ProductDiscount":null,"ProductDiscountRatio":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"HasTransactions":false,"Code":"${campaign_code}","CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo khuyến mại hóa đơn giảm giá hàng hóa theo phần trăm theo nhóm hàng hóa
    [Tags]       Ví dụ: Tạo khuyến mại theo hóa đơn Hình thức giảm giá hàng    (CHÚ Ý: KM CHO HÀNG HÓA THƯỜNG - cho Tất cả các nhóm hàng)
    ...     ex: Tổng tiền hàng > ${tong_tien_hd}=200,000 -> giảm giá ${phan_tram_giam_gia}=10% cho hàng hóa B
    [Arguments]    ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${phan_tram_giam_gia}
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json, text/plain, */*
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":3,"SalePromotions":[{"Uuid":"${ui_id}","Type":0,"PromotionType":3,"InvoiceValue":${tong_tien_hd},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":0,"ReceivedQuantity":1,"ProductDiscount":null,"ProductDiscountRatio":${phan_tram_giam_gia},"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","ReceivedProductIds":null,"ReceivedCategoryIds":"0","ReceivedEntity":{"Type":4,"conditionUuid":"${ui_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${ui_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"HasTransactions":false,"Code":"${campaign_code}","CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo khuyến mại hóa đơn giảm giá hàng hóa theo VNĐ theo nhóm hàng hóa
    [Tags]       Ví dụ: Tạo khuyến mại theo hóa đơn Hình thức giảm giá hàng    (CHÚ Ý: KM CHO HÀNG HÓA THƯỜNG - cho Tất cả các nhóm hàng)
    ...     ex: Tổng tiền hàng > ${tong_tien_hd}=200,000 -> giảm giá ${tien_giam_gia}=10000 vnđ cho hàng hóa B
    [Arguments]    ${campaign_name}     ${campaign_code}     ${tong_tien_hd}      ${tien_giam_gia}
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json, text/plain, */*
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":0,"PromotionType":3,"SalePromotions":[{"Uuid":"${ui_id}","Type":0,"PromotionType":3,"InvoiceValue":${tong_tien_hd},"PrereqProductId":null,"PrereqCategoryId":null,"PrereqCategoryIds":null,"PrereqQuantity":null,"PrereqApplySameKind":false,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":0,"ReceivedQuantity":1,"ProductDiscount":${tien_giam_gia},"ProductDiscountRatio":null,"ProductDiscountType":"VND","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"GiftIsBuyProduct":false,"ReceivedHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","ReceivedProductIds":null,"ReceivedCategoryIds":"0","ReceivedEntity":{"Type":4,"conditionUuid":"${ui_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${ui_id}"},"ReceivedProductCodes":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"HasTransactions":false,"Code":"${campaign_code}","CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo CTKM hàng hóa mua hàng theo số lượng KM tặng thêm % tích điểm
    [Tags]       Ví dụ: Tạo khuyến mại theo hàng hóa Hình thức mua hàng tặng điểm    (CHÚ Ý: KM CHO HÀNG HÓA THƯỜNG - cho Tất cả các nhóm hàng)
    ...     ex:    mua 4 hàng hóa thuộc tất cả nhóm hàng - tặng 20% điểm cộng (ví dụ 1000đ= 1 điểm cộng)    ${IsFixedQuantity}    = nhân đôi theo số lượng mua
    [Arguments]    ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${phan_tram_diem_tang}    ${is_fixed_quantity}=true
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json, text/plain, */*
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":7,"SalePromotions":[{"Uuid":"${ui_id}","Type":1,"PromotionType":7,"InvoiceValue":0,"PrereqProductId":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqQuantity":2,"Discount":null,"DiscountRatio":null,"DiscountType":"%","ReceivedProductId":null,"ReceivedCategoryId":null,"ReceivedQuantity":null,"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductIds":null,"PrereqEntity":{"Type":4,"conditionUuid":"${ui_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${ui_id}"},"PrereqProductCodes":null,"MasterProductIds":null,"CategoryIds":null,"GiftPoint":null,"GiftPointRatio":${phan_tram_diem_tang}}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"CampaignBranches":[],"IsFixedQuantity":${is_fixed_quantity},"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Tạo CTKM hàng hóa mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm
    [Tags]       Ví dụ: Tạo khuyến mại theo hàng hóa Hình thức mua hàng tặng điểm    (CHÚ Ý: KM CHO HÀNG HÓA THƯỜNG - cho Tất cả các nhóm hàng)
    ...     ex:    mua 4 hàng hóa thuộc tất cả nhóm hàng - tặng 5 điểm cộng   ${IsFixedQuantity}    = nhân đôi theo số lượng mua
    [Arguments]    ${campaign_name}     ${campaign_code}     ${so_luong_han_muc}      ${diem_tang}    ${is_fixed_quantity}=true
    ${code}    generate random string         8    [LETTERS][NUMBERS]
    ${campaign_code}    set variable if        '${campaign_code}'=='random'     ${code}     ${campaign_code}
    ${retailer_id}    get retailerid
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=utf-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json, text/plain, */*
    ${path}          catenate       /campaigns
    #### pre body
    ${start_date}    get time
    ${end_date}     add time to date     ${start_date}     365days
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # post request
    ${body}    catenate     {"Campaign":{"Id":0,"Name":"${campaign_name}","IsActive":true,"ApplyMonths":"","ApplyDates":"","Weekday":"","Hour":"","IsGlobal":true,"ForAllUser":true,"ForAllCusGroup":true,"Type":1,"PromotionType":7,"SalePromotions":[{"Uuid":"${ui_id}","Type":1,"PromotionType":7,"InvoiceValue":0,"PrereqProductId":null,"PrereqCategoryId":0,"PrereqCategoryIds":"0","PrereqQuantity":${so_luong_han_muc},"Discount":null,"DiscountRatio":null,"DiscountType":"Điểm","ReceivedProductId":null,"ReceivedCategoryId":null,"ReceivedQuantity":null,"ReceivedApplySameKind":false,"ProductDiscount":null,"ProductDiscountRatio":null,"ProductDiscountType":"%","ReceivedVoucherCampaignIds":null,"RetailerId":${retailer_id},"PrereqHirenchyCategoryStr":"sản phẩm bất kỳ trong mọi nhóm hàng","PrereqProductIds":null,"PrereqEntity":{"Type":4,"conditionUuid":"${ui_id}","CategoryIds":"0","HasVariants":false,"ProductIds":"","MasterProductIds":[],"ProductCodes":"","SubCategoryIds":[],"hasVariantsMasterProductIds":[],"Id":0,"Name":"Tất cả nhóm hàng","Uuid":"${ui_id}"},"PrereqProductCodes":null,"MasterProductIds":null,"CategoryIds":null,"GiftPoint":${diem_tang},"GiftPointRatio":null}],"StartDate":"${start_date}","EndDate":"${end_date}","BirthdayTimeType":1,"LimitPromotionUsageType":1,"RetailerId":${retailer_id},"InvoiceValueType":1,"selectedBranch":[],"selectedBranchObj":[],"selectedUser":[],"selectedUserObj":[],"selectedCustomerGroup":[],"selectedCustomerGroupObj":[],"Code":"${campaign_code}","HasTransactions":false,"IsFixedQuantity":${is_fixed_quantity},"CampaignBranches":[],"CampaignUsers":[],"CampainCustomerGroups":[]}}
    log    ${body}
    Create Session    API     ${API_CAMPAIGN}     headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     post Request    API    ${path}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}