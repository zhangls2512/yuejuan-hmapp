import { common } from '@kit.AbilityKit'
import { privacyManager } from '@kit.AppGalleryKit'
import { util } from '@kit.ArkTS'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import { netBoost } from '@kit.NetworkBoostKit'
import { AccountInfo, setAccount } from '../common/Account'
import openLink from '../common/Openlink'
import { yjRequest } from '../common/Request'

@ComponentV2
export default struct Login {
  @Consumer() isShowLoginSheet: boolean = false
  @Local path: string = ''
  @Local account: string = ''
  @Local password: string = ''
  @Local agree: boolean = false
  context = this.getUIContext().getHostContext() as common.UIAbilityContext
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  build() {
    List() {
      ListItem() {
        Column() {
          Row() {
            Text('地址')
              .fontWeight(FontWeight.Medium)
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            TextInput({
              placeholder: '请输入地址',
              text: this.path!!
            })
              .enableAutoSpacing(true)
              .layoutWeight(1)
              .type(InputType.URL)
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })

          Row() {
            Text('账号')
              .fontWeight(FontWeight.Medium)
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            TextInput({
              placeholder: '请输入账号',
              text: this.account!!
            })
              .contentType(ContentType.USER_NAME)
              .enableAutoSpacing(true)
              .layoutWeight(1)
              .maxLength(36)
              .type(InputType.USER_NAME)
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })

          Row() {
            Text('密码')
              .fontWeight(FontWeight.Medium)
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            TextInput({
              placeholder: '请输入密码',
              text: this.password!!
            })
              .contentType(ContentType.PASSWORD)
              .enableAutoSpacing(true)
              .layoutWeight(1)
              .maxLength(32)
              .type(InputType.Password)
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })

          Button('登录')
            .enabled(this.agree)
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_l')
            })
            .width('100%')
            .onClick(async () => {
              if (!this.path) {
                await promptAction.openToast({
                  message: '请输入地址'
                })
                return
              }
              if (this.account.length !== 36) {
                await promptAction.openToast({
                  message: '请输入正确的账号'
                })
                return
              }
              if (this.password.length < 8) {
                await promptAction.openToast({
                  message: '请输入正确的密码'
                })
                return
              }
              this.dialogControllerProgress.open()
              netBoost.setSceneDesc({
                scene: 'login',
                sceneEvent: netBoost.SceneEvent.SCENE_EVENT_ENTER
              })
              const authorization = 'Basic ' + new util.Base64Helper().encodeToStringSync(
                new util.TextEncoder().encodeInto(this.account + ':' + this.password))
              const res = await yjRequest(this.context, '/getAccountInfo', this.path, undefined, authorization)
              netBoost.setSceneDesc({
                scene: 'login',
                sceneEvent: netBoost.SceneEvent.SCENE_EVENT_LEAVE
              })
              this.dialogControllerProgress.close()
              if (res !== 'fail') {
                const info = JSON.parse(res).data as AccountInfo
                info.path = this.path
                await setAccount(authorization, JSON.stringify(info))
                await promptAction.openToast({
                  message: '登录成功'
                })
                this.isShowLoginSheet = false
                this.context.eventHub.emit('refreshIndex')
                this.context.eventHub.emit('refreshMe')
              }
            })
          Row() {
            Toggle({
              type: ToggleType.Checkbox,
              isOn: this.agree!!
            })
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
            Text() {
              Span('已阅读并同意')
              Span('《轩铭阅卷用户服务条款与条件》')
                .fontColor($r('sys.color.font_emphasize'))
                .onClick(async () => {
                  try {
                    const appPrivacyLink = privacyManager.getAppPrivacyMgmtInfo().privacyInfo
                      .find(item => item.type === privacyManager.AppPrivacyLinkType.USER_AGREEMENT_LINK)
                    await openLink(this.context, appPrivacyLink?.url as string)
                  } catch (err) {
                    await promptAction.openToast({
                      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
                    })
                  }
                })
              Span('《关于轩铭阅卷与隐私的声明》')
                .fontColor($r('sys.color.font_emphasize'))
                .onClick(async () => {
                  try {
                    const appPrivacyLink = privacyManager.getAppPrivacyMgmtInfo().privacyInfo
                      .find(item => item.type === privacyManager.AppPrivacyLinkType.PRIVACY_STATEMENT_LINK)
                    await openLink(this.context, appPrivacyLink?.url as string)
                  } catch (err) {
                    await promptAction.openToast({
                      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
                    })
                  }
                })
              Span('。')
            }
            .fontSize($r('sys.float.ohos_id_text_size_body3'))
            .layoutWeight(1)
          }
          .margin({
            top: $r('sys.float.ohos_id_elements_margin_vertical_l')
          })
        }
      }
      .margin({
        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
      })
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
  }
}