*** Variables ***
${browser}                  headlesschrome
${web_url}                  https://testzone17.kiotviet.vn/man/#/
${retry}                    4
${retry_interval}           25s
${timeout}                  10
${max_retries}              10

#KV
${account}                  shiptest
${password}                 kiotviet123456

#Shopee Shop
${ban_hang_shopee}          https://banhang.shopee.vn/
${shopee_shop}              kiotviet_test2021
${shopee_api_endpoint}      https://partner.shopeemobile.com
${shopee_api_partner_id}    2002879
${shopee_api_secret_key}    ee722c09999b130b71294cabe9647a1cd79447d1baa72cb5461d6cbe1ee7d676
${shopee_api_shop_id}       39732564
${shopee_auth_id}           474990

#shopee shop 2
${shopee_shope_2}           anzinshop

#Lazada Shop
${lazada_api_endpoint}      https://api.lazada.vn/rest
${lazada_access_token}      50000700f32Bk5nraaagYfowgSSi7ijUhKxVGoHOmvlq1eb940eezFlxODB3chy
${lazada_app_key}           101343
${lazada_sign_method}       sha256
${lazada_secret_key}        fq3PbbVkM8dGjPTUewuTBRCWAlO1yuql
${lazada_shop}              QUẦN ÁO BABY
${lazada_auth_id}           830

#Tiki Shop
${tiki_api_endpoint}        https://api.tiki.vn
${tiki_bearer_token}        mcVDVLNKi3SkQBisgtM7rrFE8m0L22AOJ3_LXyMolDA.Bmwf9ipB7ak3F376xqkxjATgR08lQoywWQvNo1LlIK4
${tiki_shop}                KiotViet
${tiki_auth_id}             828
${tiki_api_shop_id}         3D4E0576F1EA180F6C781B035248F2FFCA02176A

#Sendo Shop
${sendo_api_endpoint}       https://open.sendo.vn
${sendo_shop_key}           4fae271f909940dcb81c570cdbc34f56
${sendo_secret_key}         1d16c82e0ad94938ba5f31d2c49ae051
${sendo_shop}               KiotvietTest
${sendo_auth_id}            923
${sendo_api_shop_id}        852139

#tiktok Shop
${tiktok_shop}              An95 Store
${tiktok_auth_id}           831
${tiktok_app_key}           4i6kpg
${tiktok_app_secret}        491abd465c7fcbd353af8e077a5810db764662fd
${tiktok_bearer_token}      ROW_5zLfPAAAAAD-FkkvC3Jr9hXMshgcbe_I-IRAl5Ycw6BH-rFKn_dTHWGPWi6iIVRHI08SzD_PwbRrLdk8LAvgE1CaBBCWWMiH5zKCrxzbm2RLbLCfc-bOWA
${tiktok_api_shop_id}       7494627850020292845

#Api
${XTEAM_TOOL_URL}           https://xteam-internal-tools.kiotonline.com
${API_URL}                  https://testzone17.kiotviet.vn/api
${BRANCH_ID}                12360
${LATESTBRANCH}             LatestBranch_1139555_1310980
${URL}                      https://testzone17.kiotviet.vn
${USER_ADMIN}               shiptest
${USER_ND}                  shiptest
${USER_PASSWORD}            kiotviet123456
${RETAILER_NAME}            testzone17
${SALE_API_URL}             https://sale.kiotapi.com/api
${PROMO_API}                https://kvpos.com:3209/api
${WARRANTY_API}             https://kvpos.com:53310/api
${TIMESHEET_API}            https://kvpos.com:55010
${id_bang_gia_AutoPricebook}    1306498
${id_hang_hoa_AUTOPriceSync}    1012065838
${id_hh_AUTOPriceSync1_shopee}  14234788610
${API_REQUEST_URL}          https://api-man2.kiotviet.vn/api
${fb_pos_bearertoken}       Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6IndYYSJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMzEwOTgwLCJpYXQiOjE2NTY2NDE3NjQsImV4cCI6MTY1OTA2MDk2NCwicHJlZmVycmVkX3VzZXJuYW1lIjoiYWRtaW4iLCJyb2xlcyI6WyJVc2VyIl0sImt2c2VzIjoiZmE4OGUwMzBlNzM4NDViOWJmYzk2MzgyNmE2ODgyOWQiLCJrdnVpZCI6MTMxMDk4MCwia3Z1dHlwZSI6MCwia3Z1bGltaXQiOiJGYWxzZSIsImt2dWFkbWluIjoiVHJ1ZSIsImt2dWFjdCI6IlRydWUiLCJrdnVsaW1pdHRyYW5zIjoiRmFsc2UiLCJrdnVzaG93c3VtIjoiVHJ1ZSIsImt2YmlkIjoxMzA2MDAwLCJrdnJpbmRpZCI6OSwia3ZyY29kZSI6Inh0ZWFtdGVzdGF1dG8wMSIsImt2cmlkIjoxMTM5NTU1LCJrdnVyaWQiOjExMzk1NTUsImt2cmdpZCI6MzYsInBlcm1zIjoiIn0.ZnniOWlYZCORnaKlMa065D80qlQ9oLQ9baxbhoUNywtNA0UGPHYOuDPqp0MHt_wzxUPaCSNVAtDy2LhQU34HZOUYCQ2kcC8QNoHoFn577rdrWtAadx_cmjQSzrYryx26RGBcu9k-DktgH5nWE4bmR5D-dsLxWaEcBJibf37eqOdKWSvuxwczQow5kB7l4aAT2U8HtnXKkGoO8A7YocbuJ0x2tAtMOjvY4XSBgt7kf0ytecZX93cwaYsn3JZanHSalyDmNSFmxBXhQq2SiJZfEdOAL2tsyzlGwMYP10aFXycoQux2FuA5NOtpOHkiJFabzERMLoXGO1Mtm_EmgRv1Jw
${fb_pos_retailer_id}       1139555
${fb_pos_api_endpoint}      https://fbc.kiotapi.com