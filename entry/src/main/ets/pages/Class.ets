import { common } from '@kit.AbilityKit'
import { LoadingDialog, promptAction } from '@kit.ArkUI'
import copy from '../common/Pasteboard'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import ClassInfo from './Classinfo'

export interface ClassItem {
  classId: string,
  name: string,
  student: string[],
  subject: ClassSubjectItem[]
}

export interface ClassSubjectItem {
  name: string,
  teacher: string[]
}

@ComponentV2
export default struct Class {
  @Local isShowInfoSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local classArray: ClassItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local searchId: string = ''
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  info: ClassItem | undefined = undefined
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  InfoSheetBuilder() {
    ClassInfo({
      info: this.info
    })
  }

  build() {
    Scroll() {
      Column() {
        Search({
          placeholder: '请输入ID',
          value: this.searchId!!
        })
          .enableAutoSpacing(true)
          .margin({
            bottom: $r('sys.float.ohos_id_elements_margin_vertical_m')
          })
          .searchButton('搜索')
          .onSubmit(async () => {
            if (this.searchId && this.searchId.length !== 36) {
              await promptAction.openToast({
                message: '请输入有效的 ID'
              })
              return
            }
            this.loading = true
          })
        Refresh({
          refreshing: $$this.loading
        }) {
          List() {
            if (this.classArray.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
                  .textAlign(TextAlign.Center)
                  .width('100%')
              }
              .margin({
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
              })
            }
            ForEach(this.classArray, (item: ClassItem) => {
              ListItem() {
                Column() {
                  Row() {
                    Text('ID')
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                    Text(item.classId)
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
                    await copy(this.context, this.UIContext, item.classId)
                  })

                  Divider()
                    .padding({
                      left: 12,
                      right: 12
                    })
                  Row() {
                    Text('名称')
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
                    Text('详情')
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
                    this.info = item
                    this.isShowInfoSheet = true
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
                      const res = await yjRequest(this.context, '/deleteClass', {
                        id: item.classId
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
                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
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
          .height('100%')
          .onReachEnd(async () => {
            if (this.classArray.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getClassList', {
                skip: this.classArray.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const classArray = JSON.parse(res).data as ClassItem[]
                this.lastCount = classArray.length
                this.classArray = this.classArray.concat(classArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .onRefreshing(async () => {
          this.classArray = []
          this.lastCount = -1
          if (this.searchId.length !== 36) {
            const res = await yjRequest(this.context, '/getClassList', {
              skip: 0,
              limit: 10
            })
            if (res !== 'fail') {
              this.classArray = JSON.parse(res).data as ClassItem[]
              this.lastCount = this.classArray.length
            }
          }
          if (this.searchId.length === 36) {
            const res = await yjRequest(this.context, '/searchClass', {
              id: this.searchId
            })
            if (res !== 'fail') {
              this.classArray = JSON.parse(res).data as ClassItem[]
              this.lastCount = this.classArray.length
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
    .onAppear(() => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshClass', () => {
        this.loading = true
      })
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshClass')
    })
    .bindSheet(this.isShowInfoSheet!!, this.InfoSheetBuilder(), {
      height: SheetSize.FIT_CONTENT,
      preferType: this.preferType,
      title: {
        title: '班级详情'
      }
    })
  }
}