import { common } from '@kit.AbilityKit'
import { LoadingDialog, SegmentButtonV2Items, TabSegmentButtonV2 } from '@kit.ArkUI'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import { getDateStringFromTimeStamp } from '../common/Stringformat'
import Dealquestion from './Dealquestion'
import { ExamSubjectItem } from './Exam'
import Mark from './Mark'
import Markprogress from './Markprogress'

interface MarktaskItem {
  examId: string,
  examName: string,
  examType: string,
  examTime: number,
  subject: ExamSubjectItem,
  normalMarkGroupName: string[],
  arbitrateMarkGroupName: string[],
  admin: boolean,
  adminMarkGroupName: string[]
}

@ComponentV2
export default struct Marktask {
  @Provider() isShowMarkSheet: boolean = false
  @Provider() isShowDealquestionSheet: boolean = false
  @Local isShowMarkprogressSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local selectedIndex: number = 0
  @Local marktaskArray: MarktaskItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  examId = ''
  subjectName = ''
  type = ''
  markGroupNames: string[] = []
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  @Builder
  MarkSheetBuilder() {
    Mark({
      examId: this.examId,
      subjectName: this.subjectName,
      type: this.type,
      markGroupNames: this.markGroupNames
    })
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
            if (this.marktaskArray.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
              }
              .width('100%')
            }
            ForEach(this.marktaskArray, (item: MarktaskItem, index) => {
              ListItem() {
                Column() {
                  Text(item.examName)
                    .enableAutoSpacing(true)
                    .fontSize($r('sys.float.ohos_id_text_size_dialog_tittle'))
                    .fontWeight(FontWeight.Bold)
                  Text() {
                    Span('类型：')
                      .fontWeight(FontWeight.Medium)
                    Span(item.examType)
                  }
                  .enableAutoSpacing(true)
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  Text() {
                    Span('时间：')
                      .fontWeight(FontWeight.Medium)
                    Span(getDateStringFromTimeStamp(item.examTime))
                  }
                  .margin({
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  Text() {
                    Span('科目：')
                      .fontWeight(FontWeight.Medium)
                    Span(item.subject.name)
                  }
                  .enableAutoSpacing(true)
                  .margin({
                    bottom: this.selectedIndex === 1 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m'),
                    top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                  })

                  if (this.selectedIndex === 0) {
                    if (item.normalMarkGroupName.length > 0) {
                      Divider()
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      Row() {
                        Text('普通【' + item.normalMarkGroupName.join('、') + '】')
                          .enableAutoSpacing(true)
                          .layoutWeight(1)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        if (item.subject.markStatus === 'paused') {
                          Text('未开始')
                            .fontColor($r('sys.color.font_secondary'))
                        }
                        if (item.subject.markStatus === 'processing') {
                          Text('阅卷')
                            .fontColor($r('sys.color.font_emphasize'))
                            .onClick(() => {
                              this.examId = item.examId
                              this.subjectName = item.subject.name
                              this.type = 'normal'
                              this.markGroupNames = item.normalMarkGroupName
                              this.isShowMarkSheet = true
                            })
                        }
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    }
                    if (item.arbitrateMarkGroupName.length > 0) {
                      Divider()
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      Row() {
                        Text('仲裁【' + item.arbitrateMarkGroupName.join('、') + '】')
                          .enableAutoSpacing(true)
                          .layoutWeight(1)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        if (item.subject.markStatus === 'paused') {
                          Text('未开始')
                            .fontColor($r('sys.color.font_secondary'))
                        }
                        if (item.subject.markStatus === 'processing') {
                          Text('仲裁')
                            .fontColor($r('sys.color.font_emphasize'))
                            .onClick(() => {
                              this.examId = item.examId
                              this.subjectName = item.subject.name
                              this.type = 'arbitrate'
                              this.markGroupNames = item.arbitrateMarkGroupName
                              this.isShowMarkSheet = true
                            })
                        }
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    }
                    if (item.admin) {
                      Divider()
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      Row() {
                        Text('科组长')
                          .layoutWeight(1)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        Text('阅卷进度')
                          .fontColor($r('sys.color.font_emphasize'))
                          .onClick(() => {
                            this.examId = item.examId
                            this.subjectName = item.subject.name
                            this.isShowMarkprogressSheet = true
                          })
                        if (item.subject.subjectiveQuestion.length > 0) {
                          Text('处理问题卷')
                            .fontColor($r('sys.color.font_emphasize'))
                            .margin({
                              left: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                            })
                            .onClick(() => {
                              this.examId = item.examId
                              this.subjectName = item.subject.name
                              this.isShowDealquestionSheet = true
                            })
                        }
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    }
                    if (item.adminMarkGroupName.length > 0) {
                      Divider()
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      Row() {
                        Text('题组长【' + item.adminMarkGroupName.join('、') + '】')
                          .enableAutoSpacing(true)
                          .layoutWeight(1)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        Text('阅卷进度')
                          .fontColor($r('sys.color.font_emphasize'))
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                          .onClick(() => {
                            this.examId = item.examId
                            this.subjectName = item.subject.name
                            this.isShowMarkprogressSheet = true
                          })
                        Text('处理问题卷')
                          .fontColor($r('sys.color.font_emphasize'))
                          .onClick(() => {
                            this.examId = item.examId
                            this.subjectName = item.subject.name
                            this.isShowDealquestionSheet = true
                          })
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    }
                    Divider()
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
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
            if (this.marktaskArray.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getMarkTaskList', {
                end: this.selectedIndex === 0 ? false : true,
                skip: this.marktaskArray.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const marktaskArray = JSON.parse(res).data as MarktaskItem[]
                this.lastCount = marktaskArray.length
                this.marktaskArray = this.marktaskArray.concat(marktaskArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .layoutWeight(1)
        .onRefreshing(async () => {
          this.marktaskArray = []
          this.lastCount = -1
          const res = await yjRequest(this.context, '/getMarkTaskList', {
            end: this.selectedIndex === 0 ? false : true,
            skip: 0,
            limit: 10
          })
          if (res !== 'fail') {
            this.marktaskArray = JSON.parse(res).data as MarktaskItem[]
            this.lastCount = this.marktaskArray.length
          }
          this.loading = false
        })

        Row()
          .bindContentCover(this.isShowDealquestionSheet!!, this.DealquestionSheetBuilder(), ModalTransition.ALPHA)
      }
      .alignItems(HorizontalAlign.Start)
      .bindContentCover(this.isShowMarkSheet!!, this.MarkSheetBuilder(), ModalTransition.ALPHA)
    }
    .padding({
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      top: this.preferType === SheetType.BOTTOM ? 0 : $r('sys.float.ohos_id_default_padding_top')
    })
    .onAppear(() => {
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshMarktask', () => {
        this.loading = true
      })
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshMarktask')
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