import { common } from '@kit.AbilityKit'
import { LoadingDialog, SegmentButtonV2Items, TabSegmentButtonV2 } from '@kit.ArkUI'
import { getAccountInfo } from '../common/Account'
import copy from '../common/Pasteboard'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import { getDateStringFromTimeStamp } from '../common/Stringformat'
import Dealquestion from './Dealquestion'
import Markprogress from './Markprogress'

export interface ExamSubjectItem {
  name: string,
  markStatus: string,
  subjectiveQuestion: object[]
}

interface ExamItem {
  examId: string,
  name: string,
  type: string,
  time: number,
  subject: ExamSubjectItem[]
}

@ComponentV2
export default struct Exam {
  @Provider() isShowDealquestionSheet: boolean = false
  @Local isShowMarkprogressSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local selectedIndex: number = 0
  @Local examArray: ExamItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local type: string = ''
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  examId = ''
  subjectName = ''
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  async refreshType() {
    const accountInfo = await getAccountInfo()
    this.type = accountInfo.type
  }

  @Builder
  MarkprogressSheetBuilder() {
    Markprogress({
      examId: this.examId,
      subjectName: this.subjectName
    })
  }

  @Builder
  DealquestionSheetBuilder() {
    Dealquestion({
      examId: this.examId,
      subjectName: this.subjectName
    })
  }

  build() {
    Scroll() {
      Column() {
        TabSegmentButtonV2({
          items: new SegmentButtonV2Items([
            { text: '进行中' },
            { text: '已结束' }
          ]),
          selectedIndex: this.selectedIndex!!,
          enableStateAnimation: true,
          onItemClicked: () => {
            this.loading = true
          }
        })
          .margin({
            bottom: $r('sys.float.ohos_id_elements_margin_vertical_l')
          })
        Refresh({
          refreshing: $$this.loading
        }) {
          List() {
            if (this.examArray.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
              }
              .width('100%')
            }
            ForEach(this.examArray, (item: ExamItem, index) => {
              ListItem() {
                Column() {
                  Text(item.name)
                    .enableAutoSpacing(true)
                    .fontSize($r('sys.float.ohos_id_text_size_dialog_tittle'))
                    .fontWeight(FontWeight.Bold)
                  Text() {
                    Span('类型：')
                      .fontWeight(FontWeight.Medium)
                    Span(item.type)
                  }
                  .enableAutoSpacing(true)
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  Text() {
                    Span('时间：')
                      .fontWeight(FontWeight.Medium)
                    Span(getDateStringFromTimeStamp(item.time))
                  }
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  Text() {
                    Span('ID：')
                      .fontWeight(FontWeight.Medium)
                    Span(item.examId)
                      .fontColor($r('sys.color.font_emphasize'))
                      .onClick(async () => {
                        await copy(this.context, this.UIContext, item.examId)
                      })
                  }
                  .margin({
                    bottom: $r('sys.float.ohos_id_elements_margin_vertical_m'),
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  ForEach(item.subject, (subjectItem: ExamSubjectItem) => {
                    Divider()
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    Row() {
                      Text('【' + subjectItem.name + '】')
                        .enableAutoSpacing(true)
                        .layoutWeight(1)
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      if (this.selectedIndex === 0 && this.type === 'admin') {
                        if (subjectItem.markStatus === 'paused') {
                          Text('开始')
                            .fontColor($r('sys.color.font_emphasize'))
                            .margin({
                              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                            })
                            .onClick(async () => {
                              const promptAction = this.UIContext.getPromptAction()
                              const data = await promptAction.showDialog({
                                title: '提示',
                                message: '确定开始阅卷？',
                                buttons: [
                                  {
                                    text: '取消',
                                    color: $r('sys.color.font_primary')
                                  },
                                  {
                                    text: '确定',
                                    color: $r('sys.color.font_emphasize')
                                  }
                                ]
                              })
                              if (data.index === 1) {
                                this.dialogControllerProgress.open()
                                const res = await yjRequest(this.context, '/updateExamSubjectMarkStatus', {
                                  id: item.examId,
                                  name: subjectItem.name,
                                  markStatus: 'processing'
                                })
                                this.dialogControllerProgress.close()
                                if (res !== 'fail') {
                                  await promptAction.openToast({
                                    message: '开始成功'
                                  })
                                  this.loading = true
                                }
                              }
                            })
                        }
                        if (subjectItem.markStatus === 'processing') {
                          Text('暂停')
                            .fontColor($r('sys.color.font_emphasize'))
                            .margin({
                              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                            })
                            .onClick(async () => {
                              const promptAction = this.UIContext.getPromptAction()
                              const data = await promptAction.showDialog({
                                title: '提示',
                                message: '确定暂停阅卷？',
                                buttons: [
                                  {
                                    text: '取消',
                                    color: $r('sys.color.font_primary')
                                  },
                                  {
                                    text: '确定',
                                    color: $r('sys.color.font_emphasize')
                                  }
                                ]
                              })
                              if (data.index === 1) {
                                this.dialogControllerProgress.open()
                                const res = await yjRequest(this.context, '/updateExamSubjectMarkStatus', {
                                  id: item.examId,
                                  name: subjectItem.name,
                                  markStatus: 'paused'
                                })
                                this.dialogControllerProgress.close()
                                if (res !== 'fail') {
                                  await promptAction.openToast({
                                    message: '暂停成功'
                                  })
                                  this.loading = true
                                }
                              }
                            })
                          Text('结束')
                            .fontColor($r('sys.color.font_emphasize'))
                            .margin({
                              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                            })
                            .onClick(async () => {
                              const promptAction = this.UIContext.getPromptAction()
                              const data = await promptAction.showDialog({
                                title: '提示',
                                message: '确定结束阅卷？',
                                buttons: [
                                  {
                                    text: '取消',
                                    color: $r('sys.color.font_primary')
                                  },
                                  {
                                    text: '确定',
                                    color: $r('sys.color.font_emphasize')
                                  }
                                ]
                              })
                              if (data.index === 1) {
                                this.dialogControllerProgress.open()
                                const res = await yjRequest(this.context, '/updateExamSubjectMarkStatus', {
                                  id: item.examId,
                                  name: subjectItem.name,
                                  markStatus: 'end'
                                })
                                this.dialogControllerProgress.close()
                                if (res !== 'fail') {
                                  await promptAction.openToast({
                                    message: '结束成功'
                                  })
                                  this.loading = true
                                }
                              }
                            })
                        }
                        if (subjectItem.markStatus !== 'end') {
                          Text('阅卷进度')
                            .fontColor($r('sys.color.font_emphasize'))
                            .onClick(() => {
                              this.examId = item.examId
                              this.subjectName = subjectItem.name
                              this.isShowMarkprogressSheet = true
                            })
                          if (subjectItem.subjectiveQuestion.length > 0) {
                            Text('处理问题卷')
                              .fontColor($r('sys.color.font_emphasize'))
                              .margin({
                                left: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                              })
                              .onClick(() => {
                                this.examId = item.examId
                                this.subjectName = subjectItem.name
                                this.isShowDealquestionSheet = true
                              })
                          }
                        }
                        if (subjectItem.markStatus === 'end') {
                          Text('重启')
                            .fontColor($r('sys.color.font_emphasize'))
                            .onClick(async () => {
                              const promptAction = this.UIContext.getPromptAction()
                              const data = await promptAction.showDialog({
                                title: '提示',
                                message: '确定重新阅卷？',
                                buttons: [
                                  {
                                    text: '取消',
                                    color: $r('sys.color.font_primary')
                                  },
                                  {
                                    text: '确定',
                                    color: $r('sys.color.font_emphasize')
                                  }
                                ]
                              })
                              if (data.index === 1) {
                                this.dialogControllerProgress.open()
                                const res = await yjRequest(this.context, '/updateExamSubjectMarkStatus', {
                                  id: item.examId,
                                  name: subjectItem.name,
                                  markStatus: 'paused'
                                })
                                this.dialogControllerProgress.close()
                                if (res !== 'fail') {
                                  await promptAction.openToast({
                                    message: '重启成功'
                                  })
                                  this.loading = true
                                }
                              }
                            })
                        }
                      }
                      if (this.selectedIndex === 1) {
                        Text('阅卷已结束。')
                          .fontColor($r('sys.color.font_secondary'))
                      }
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  })
                  if (item.subject.length > 0) {
                    Divider()
                      .margin({
                        bottom: $r('sys.float.ohos_id_elements_margin_vertical_m'),
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                  }
                  if (this.selectedIndex === 0) {
                    Row() {
                      Button('结束')
                        .layoutWeight(1)
                        .role(ButtonRole.ERROR)
                        .onClick(async () => {
                          const promptAction = this.UIContext.getPromptAction()
                          const data = await promptAction.showDialog({
                            title: '提示',
                            message: '确定结束？',
                            buttons: [
                              {
                                text: '取消',
                                color: $r('sys.color.font_primary')
                              },
                              {
                                text: '确定',
                                color: $r('sys.color.warning')
                              }
                            ]
                          })
                          if (data.index === 1) {
                            this.dialogControllerProgress.open()
                            const res = await yjRequest(this.context, '/endExam', {
                              id: item.examId
                            })
                            this.dialogControllerProgress.close()
                            if (res !== 'fail') {
                              await promptAction.openToast({
                                message: '结束成功'
                              })
                              this.loading = true
                            }
                          }
                        })
                      Blank()
                        .width($r('sys.float.ohos_id_elements_margin_horizontal_m'))
                      Button('删除')
                        .layoutWeight(1)
                        .role(ButtonRole.ERROR)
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
                                text: '确定',
                                color: $r('sys.color.warning')
                              }
                            ]
                          })
                          if (data.index === 1) {
                            this.dialogControllerProgress.open()
                            const res = await yjRequest(this.context, '/deleteExam', {
                              id: item.examId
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
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  if (this.selectedIndex === 1) {
                    Button('重启')
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                      .width('100%')
                      .onClick(async () => {
                        const promptAction = this.UIContext.getPromptAction()
                        const data = await promptAction.showDialog({
                          title: '提示',
                          message: '确定重启？',
                          buttons: [
                            {
                              text: '取消',
                              color: $r('sys.color.font_primary')
                            },
                            {
                              text: '确定',
                              color: $r('sys.color.font_emphasize')
                            }
                          ]
                        })
                        if (data.index === 1) {
                          this.dialogControllerProgress.open()
                          const res = await yjRequest(this.context, '/restartExam', {
                            id: item.examId
                          })
                          this.dialogControllerProgress.close()
                          if (res !== 'fail') {
                            await promptAction.openToast({
                              message: '重启成功'
                            })
                            this.loading = true
                          }
                        }
                      })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                .borderColor($r('sys.color.font_primary'))
                .borderWidth(1)
                .borderRadius($r('sys.float.ohos_id_corner_radius_default_l'))
                .padding($r('sys.float.ohos_id_card_margin_middle'))
                .width('100%')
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
            if (this.examArray.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getExamList', {
                end: this.selectedIndex === 0 ? false : true,
                skip: this.examArray.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const examArray = JSON.parse(res).data as ExamItem[]
                this.lastCount = examArray.length
                this.examArray = this.examArray.concat(examArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .layoutWeight(1)
        .onRefreshing(async () => {
          this.examArray = []
          this.lastCount = -1
          const res = await yjRequest(this.context, '/getExamList', {
            end: this.selectedIndex === 0 ? false : true,
            skip: 0,
            limit: 10
          })
          if (res !== 'fail') {
            this.examArray = JSON.parse(res).data as ExamItem[]
            this.lastCount = this.examArray.length
          }
          this.loading = false
        })
      }
      .alignItems(HorizontalAlign.Start)
      .bindContentCover(this.isShowDealquestionSheet!!, this.DealquestionSheetBuilder(), ModalTransition.ALPHA)
    }
    .padding({
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      top: this.preferType === SheetType.BOTTOM ? 0 : $r('sys.float.ohos_id_default_padding_top')
    })
    .onAppear(async () => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshExam', async () => {
        await this.refreshType()
        this.loading = true
      })
      await this.refreshType()
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshExam')
    })
    .bindSheet(this.isShowMarkprogressSheet!!, this.MarkprogressSheetBuilder(), {
      preferType: this.preferType,
      title: {
        title: '阅卷进度'
      },
      onDisappear: () => {
        this.examId = ''
        this.subjectName = ''
      }
    })
  }
}