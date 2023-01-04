*** Variables ***
${browser}                  headlesschrome
${web_url}                  https://xteamtestauto01.kiotviet.vn/man/#/
${retry}                    5
${retry_interval}           25s
${timeout}                  30
${max_retries}              3

#KV
${account}                  admin
${password}                 123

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
${lazada_api_shop_id}       200165964007
${lazada_auth_id}           830

#Tiki Shop
${tiki_api_endpoint}        https://api.tiki.vn
${tiki_bearer_token}        mcVDVLNKi3SkQBisgtM7rrFE8m0L22AOJ3_LXyMolDA.Bmwf9ipB7ak3F376xqkxjATgR08lQoywWQvNo1LlIK4
${tiki_shop}                KiotViet
${tiki_auth_id}             828
${tiki_api_shop_id}         110571

#Sendo Shop
${sendo_api_endpoint}       https://open.sendo.vn
${sendo_shop_key}           4fae271f909940dcb81c570cdbc34f56
${sendo_secret_key}         1d16c82e0ad94938ba5f31d2c49ae051
${sendo_shop}               KiotvietTest
${sendo_auth_id}            923
${sendo_api_shop_id}        852139

#Tiktok Shop
${tiktok_shop}              An95 Store
${tiktok_auth_id}           831
${tiktok_app_key}           4i6kpg
${tiktok_app_secret}        491abd465c7fcbd353af8e077a5810db764662fd
${tiktok_bearer_token}      ROW_g-hk6AAAAABStHkgIse9WUFEUs1cF4T71IXrTY11jqU1DifkfgxnG7miGrcnBacaY1n9gFWYVn7Ofde_f-kHJnPhLol5ushn
${tiktok_api_shop_id}       7494627850020292845

#Api
${XTEAM_TOOL_URL}           https://xteam-internal-tools.kiotonline.com
${API_URL}                  https://xteamtestauto01.kiotviet.vn/api     #https://api-man.kiotviet.vn/api
${CHANNEL_API}              https://omni.kiotapi.com
${CHANNEL_API_v2}           https://omni.kiotapi.com
${BRANCH_ID}                1306000
${LATESTBRANCH}             LatestBranch_1139555_1310980
${URL}                      https://xteamtestauto01.kiotviet.vn
${USER_ADMIN}               admin
${USER_ND}                  admin
${USER_PASSWORD}            123
${RETAILER_NAME}            xteamtestauto01
${SALE_API_URL}             https://sale.kiotapi.com/api
${PROMO_API}                https://kvpos.com:3209/api
${WARRANTY_API}             https://kvpos.com:53310/api
${TIMESHEET_API}            https://kvpos.com:55010
${API_REQUEST_URL}          https://api-man.kiotviet.vn/api

${fb_pos_bearertoken}       Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImtpZCI6IndYYSJ9.eyJpc3MiOiJrdnNzand0Iiwic3ViIjoxMzEwOTgwLCJpYXQiOjE2NjQ5NDU0NTAsImV4cCI6MTY2NzM2NDY1MCwicHJlZmVycmVkX3VzZXJuYW1lIjoiYWRtaW4iLCJyb2xlcyI6WyJVc2VyIl0sImt2c2VzIjoiNGM0ZGU4ZjgyYjUwNGJmNWEwMzIyNmJlMTVkZTM3MTAiLCJrdnVpZCI6MTMxMDk4MCwia3Z1dHlwZSI6MCwia3Z1bGltaXQiOiJGYWxzZSIsImt2dWFkbWluIjoiVHJ1ZSIsImt2dWFjdCI6IlRydWUiLCJrdnVsaW1pdHRyYW5zIjoiRmFsc2UiLCJrdnVzaG93c3VtIjoiVHJ1ZSIsImt2YmlkIjoxMzA2MDAwLCJrdnJpbmRpZCI6OSwia3ZyY29kZSI6Inh0ZWFtdGVzdGF1dG8wMSIsImt2cmlkIjoxMTM5NTU1LCJrdnVyaWQiOjExMzk1NTUsImt2cmdpZCI6MzYsInBlcm1zIjoiIn0.oyNNevbeRkuO7ukCBqvXomR_j8JI8KsHpUc2XVy7CjCcA-EO6-XklFmYRTc8iF1oagkbhf2A_jJzpqOtOy1f-9Rc5b7989Cf4szFhUoUL13DLfkJDxULboqieAT6hVItxZ_0FR-fynzRXJycJ1wcPJ7QOr4RdVkmdUKcLbJsx3vFyf9qQ3SbCYl8-nZhAvvkdmDSOemRp1M6lAhGbD01CgXObJJU2vnYN-ll-33NBLpcwYoHm8EH66aUDDd0p0QEJ4LbIk3JJvSu53MtPCOQRKH0Qw1mYXhxnu3iTJ2YXc2ToLOzIaNc4zdFR59kka0h32NOn2noDljxULy1w2P9Tg
${fb_pos_retailer_id}       1139555
${fb_pos_api_endpoint}      https://fbc.kiotapi.com
${endpoint_kvpos_oders}     https://kol.kiotonline.com

