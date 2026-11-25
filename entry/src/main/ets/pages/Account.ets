import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction, SegmentButtonV2Items, TabSegmentButtonV2 } from '@kit.ArkUI'
import { getAccountInfo } from '../common/Account'
import copy from '../common/Pasteboard'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import NewAccount from './Newaccount'
import UpdateAccount from './Updateaccount'

interface Item {
  account: string,
  name: string
}

@ComponentV2
export default struct Account {
  @Provider() isShowNewSheet: boolean = false
  @Provider() isShowUpdateSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local selectedIndex: number = 0
  @Local accountArray: Item[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local searchAccount: string = ''
  @Local type: string = ''
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  account = ''
  name = ''
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  async refreshType() {
    const accountInfo = await getAccountInfo()
    if (accountInfo) {
      const type = accountInfo.type
      if (type === 'admin') {
        this.type = accountInfo.schoolId ? '学校管理员' : '联考管理员'
      } else {
        this.type = ''
      }
    }
  }

  @Builder
  NewSheetBuilder() {
    NewAccount({
      type: this.selectedIndex === 0 ? 'teacher' : 'student'
    })
  }

  @Builder
  UpdateSheetBuilder() {
    UpdateAccount({
      account: this.account,
      editName: this.name
    })
  }

  build() {
    Scroll() {
      Column() {
        if (this.type === '学校管理员') {
          TabSegmentButtonV2({
            items: new SegmentButtonV2Items([
              { text: '老师' },
              { text: '学生' }
            ]),
            selectedIndex: this.selectedIndex!!,
            enableStateAnimation: true,
            onItemClicked: () => {
              this.loading = true
            }
          })
            .margin({
              bottom: $r('sys.float.ohos_id_elements_margin_vertical_m')
            })
        }
        Column() {
          Image($r('app.media.new_white'))
        }
        .bindTips('新增')
        .borderRadius(20)
        .height(40)
        .keyboardShortcut('N', [ModifierKey.CTRL, ModifierKey.SHIFT])
        .padding(11)
        .stateStyles({
          normal: {
            .backgroundColor($r('sys.color.background_emphasize'))
          },
          hovered: {
            .backgroundColor('#0754EB')
          },
          pressed: {
            .backgroundColor('#0A50DE')
          }
        })
        .width(40)
        .onClick(() => {
          this.isShowNewSheet = true
        })
        .bindSheet(this.isShowNewSheet!!, this.NewSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          preferType: this.preferType,
          title: {
            title: '新增账号'
          }
        })

        Search({
          placeholder: '请输入账号',
          value: this.searchAccount!!
        })
          .enableAutoSpacing(true)
          .margin({
            bottom: $r('sys.float.ohos_id_elements_margin_vertical_l'),
            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
          .searchButton('搜索')
          .onSubmit(async () => {
            if (this.searchAccount && this.searchAccount.length !== 36) {
              await promptAction.openToast({
                message: '请输入有效的账号'
              })
              return
            }
            this.loading = true
          })
        Refresh({
          refreshing: $$this.loading
        }) {
          List() {
            if (this.accountArray.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
              }
              .width('100%')
            }
            ForEach(this.accountArray, (item: Item, index) => {
              ListItem() {
                Column() {
                  Row() {
                    Text('账号')
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Text(item.account)
                      .fontColor($r('sys.color.font_secondary'))
                      .fontSize($r('sys.float.ohos_id_text_size_body2'))
                      .layoutWeight(1)
                      .textAlign(TextAlign.End)
                  }
                  .borderRadius(12)
                  .padding(12)
                  .stateStyles({
                    normal: {
                      .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                    },
                    hovered: {
                      .backgroundColor($r('sys.color.interactive_hover'))
                    },
                    pressed: {
                      .backgroundColor($r('sys.color.interactive_pressed'))
                    }
                  })
                  .onClick(async () => {
                    await copy(this.context, this.UIContext, item.account)
                  })

                  Divider()
                    .padding({
                      left: 12,
                      right: 12
                    })
                  Row() {
                    Text('姓名')
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Text(item.name)
                      .enableAutoSpacing(true)
                      .fontColor($r('sys.color.font_secondary'))
                      .fontSize($r('sys.float.ohos_id_text_size_body2'))
                      .layoutWeight(1)
                      .textAlign(TextAlign.End)
                  }
                  .borderRadius(12)
                  .padding(12)

                  Divider()
                    .padding({
                      left: 12,
                      right: 12
                    })
                  Row() {
                    Text('修改姓名')
                      .fontWeight(FontWeight.Medium)
                      .layoutWeight(1)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Image($r('app.media.right'))
                      .fillColor($r('sys.color.icon_fourth'))
                      .height(12)
                      .width(12)
                  }
                  .borderRadius(12)
                  .padding(12)
                  .stateStyles({
                    normal: {
                      .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                    },
                    hovered: {
                      .backgroundColor($r('sys.color.interactive_hover'))
                    },
                    pressed: {
                      .backgroundColor($r('sys.color.interactive_pressed'))
                    }
                  })
                  .onClick(() => {
                    this.account = item.account
                    this.name = item.name
                    this.isShowUpdateSheet = true
                  })

                  Divider()
                    .padding({
                      left: 12,
                      right: 12
                    })
                  Row() {
                    Text('重置密码')
                      .fontColor($r('sys.color.warning'))
                      .fontWeight(FontWeight.Medium)
                      .layoutWeight(1)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Image($r('app.media.right'))
                      .fillColor($r('sys.color.icon_fourth'))
                      .height(12)
                      .width(12)
                  }
                  .borderRadius(12)
                  .padding(12)
                  .stateStyles({
                    normal: {
                      .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                    },
                    hovered: {
                      .backgroundColor($r('sys.color.interactive_hover'))
                    },
                    pressed: {
                      .backgroundColor($r('sys.color.interactive_pressed'))
                    }
                  })
                  .onClick(async () => {
                    this.dialogControllerProgress.open()
                    const res = await yjRequest(this.context, '/resetAccountPassword', {
                      account: item.account
                    })
                    this.dialogControllerProgress.close()
                    if (res !== 'fail') {
                      await promptAction.openToast({
                        message: '重置成功'
                      })
                    }
                  })

                  Divider()
                    .padding({
                      left: 12,
                      right: 12
                    })
                  Row() {
                    Text('删除')
                      .fontColor($r('sys.color.warning'))
                      .fontWeight(FontWeight.Medium)
                      .layoutWeight(1)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Image($r('app.media.right'))
                      .fillColor($r('sys.color.icon_fourth'))
                      .height(12)
                      .width(12)
                  }
                  .borderRadius(12)
                  .padding(12)
                  .stateStyles({
                    normal: {
                      .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                    },
                    hovered: {
                      .backgroundColor($r('sys.color.interactive_hover'))
                    },
                    pressed: {
                      .backgroundColor($r('sys.color.interactive_pressed'))
                    }
                  })
                  .onClick(async () => {
                    const promptAction = this.UIContext.getPromptAction()
                    const data = await promptAction.showDialog({
                      title: '提示',
                      message: '删除成功后无法恢复，确定删除？',
                      buttons: [
                        {
                          text: '取消',
                          color: $r('sys.color.font_primary')
                        },
                        {
                          text: '删除',
                          color: $r('sys.color.warning')
                        }
                      ]
                    })
                    if (data.index === 1) {
                      this.dialogControllerProgress.open()
                      const res = await yjRequest(this.context, '/deleteAccount', {
                        account: item.account
                      })
                      this.dialogControllerProgress.close()
                      if (res !== 'fail') {
                        await promptAction.openToast({
                          message: '删除成功'
                        })
                        this.loading = true
                      }
                    }
                  })
                }
                .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
                .padding($r('sys.float.ohos_id_corner_radius_mark'))
              }
              .margin({
                top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
            })
            if (this.endLoading) {
              ListItem() {
                LoadingProgress()
                  .width('20%')
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
              .width('100%')
            }
            ListItem()
              .margin({
                bottom: 80
              })
          }
          .onReachEnd(async () => {
            if (this.accountArray.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getAccountList', {
                type: this.selectedIndex === 0 ? 'teacher' : 'student',
                skip: this.accountArray.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const accountArray = JSON.parse(res).data as Item[]
                this.lastCount = accountArray.length
                this.accountArray = this.accountArray.concat(accountArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .layoutWeight(1)
        .onRefreshing(async () => {
          this.accountArray = []
          this.lastCount = -1
          if (this.searchAccount.length !== 36) {
            const res = await yjRequest(this.context, '/getAccountList', {
              type: this.selectedIndex === 0 ? 'teacher' : 'student',
              skip: 0,
              limit: 10
            })
            if (res !== 'fail') {
              this.accountArray = JSON.parse(res).data as Item[]
              this.lastCount = this.accountArray.length
            }
          }
          if (this.searchAccount.length === 36) {
            const res = await yjRequest(this.context, '/searchAccount', {
              type: this.selectedIndex === 0 ? 'teacher' : 'student',
              account: this.searchAccount
            })
            if (res !== 'fail') {
              this.accountArray = JSON.parse(res).data as Item[]
              this.lastCount = -1
            }
          }
          this.loading = false
        })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .padding({
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      top: this.preferType === SheetType.BOTTOM ? 0 : $r('sys.float.ohos_id_default_padding_top')
    })
    .onAppear(async () => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshAccount', async () => {
        await this.refreshType()
        this.loading = true
      })
      await this.refreshType()
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshAccount')
    })
    .bindSheet(this.isShowUpdateSheet!!, this.UpdateSheetBuilder(), {
      height: SheetSize.FIT_CONTENT,
      preferType: this.preferType,
      title: {
        title: '修改姓名'
      },
      onDisappear: () => {
        this.account = ''
        this.name = ''
      }
    })
  }
}