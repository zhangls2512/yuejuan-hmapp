import { common } from '@kit.AbilityKit'
import { LoadingDialog } from '@kit.ArkUI'
import { getAccountInfo } from '../common/Account'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import { getDateStringFromTimeStamp } from '../common/Stringformat'

interface StudentScorereportItem {
  id: string,
  name: string,
  subject: string,
  examName: string,
  examType: string,
  createTime: number,
  info: StudentScorereportInfo
}

interface StudentScorereportInfo {
  totalScoreWithExtra: number,
  totalScoreWithoutExtra: number,
  extraTotalScore: number,
  fuScore?: number,
  level?: string,
  subject: StudentScorereportSubjectItem[]
}

interface StudentScorereportSubjectItem {
  name: string,
  totalScoreWithExtra: number,
  totalScoreWithoutExtra: number,
  extraTotalScore: number,
  fuScore?: number,
  level?: string
}

@ComponentV2
export default struct Scorereport {
  @Local preferType: SheetType = SheetType.CENTER
  @Local studentScorereportArray: StudentScorereportItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local type: string = ''
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  async refreshType() {
    const accountInfo = await getAccountInfo()
    if (accountInfo) {
      this.type = accountInfo.type
      if (accountInfo.type === '老师') {
      }
    }
  }

  build() {
    Scroll() {
      Column() {
        if (this.type === 'student') {
          Refresh({
            refreshing: $$this.loading
          }) {
            List() {
              if (this.studentScorereportArray.length === 0 && !this.loading) {
                ListItem() {
                  Text('无数据')
                }
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                })
                .width('100%')
              }
              ForEach(this.studentScorereportArray, (item: StudentScorereportItem, index) => {
                ListItem() {
                  Column() {
                    Text(item.name)
                      .enableAutoSpacing(true)
                      .fontSize($r('sys.float.ohos_id_text_size_dialog_tittle'))
                      .fontWeight(FontWeight.Bold)
                    Text() {
                      Span('考试名称：')
                        .fontWeight(FontWeight.Medium)
                      Span(item.examName)
                    }
                    .enableAutoSpacing(true)
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Text() {
                      Span('考试类型：')
                        .fontWeight(FontWeight.Medium)
                      Span(item.examType)
                    }
                    .enableAutoSpacing(true)
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Text() {
                      Span('科目：')
                        .fontWeight(FontWeight.Medium)
                      Span(item.subject)
                    }
                    .enableAutoSpacing(true)
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Text() {
                      Span('时间：')
                        .fontWeight(FontWeight.Medium)
                      Span(getDateStringFromTimeStamp(item.createTime))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    if (item.subject !== '多学科') {
                      Text() {
                        Span('分数（含附加题）：')
                          .fontWeight(FontWeight.Medium)
                        Span(String(item.info.totalScoreWithExtra))
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })

                      Text() {
                        Span('分数（不含附加题）：')
                          .fontWeight(FontWeight.Medium)
                        Span(String(item.info.totalScoreWithoutExtra))
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })

                      Text() {
                        Span('附加题分数：')
                          .fontWeight(FontWeight.Medium)
                        Span(String(item.info.extraTotalScore))
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })

                      if (item.info.fuScore !== undefined) {
                        Text() {
                          Span('赋分：')
                            .fontWeight(FontWeight.Medium)
                          Span(String(item.info.fuScore))
                        }
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      }
                      if (item.info.level !== undefined) {
                        Text() {
                          Span('等级：')
                            .fontWeight(FontWeight.Medium)
                          Span(item.info.level)
                        }
                        .enableAutoSpacing(true)
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      }
                    }
                    if (item.subject === '多学科') {
                      ForEach(item.info.subject, (subjectItem: StudentScorereportSubjectItem) => {
                        Divider()
                          .margin({
                            top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                          })
                        Row() {
                          Text('【' + subjectItem.name + '】')
                            .enableAutoSpacing(true)
                            .fontWeight(FontWeight.Medium)
                            .width('35%')
                          Blank()
                            .width('5%')
                          Column() {
                            Text() {
                              Span('分数（含附加题）：')
                                .fontWeight(FontWeight.Medium)
                              Span(String(subjectItem.totalScoreWithExtra))
                            }

                            Text() {
                              Span('分数（不含附加题）：')
                                .fontWeight(FontWeight.Medium)
                              Span(String(subjectItem.totalScoreWithoutExtra))
                            }
                            .margin({
                              top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                            })

                            Text() {
                              Span('附加题分数：')
                                .fontWeight(FontWeight.Medium)
                              Span(String(subjectItem.extraTotalScore))
                            }
                            .margin({
                              top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                            })

                            if (subjectItem.fuScore !== undefined) {
                              Text() {
                                Span('赋分：')
                                  .fontWeight(FontWeight.Medium)
                                Span(String(subjectItem.fuScore))
                              }
                              .margin({
                                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                              })
                            }
                            if (subjectItem.level !== undefined) {
                              Text() {
                                Span('等级：')
                                  .fontWeight(FontWeight.Medium)
                                Span(subjectItem.level)
                              }
                              .enableAutoSpacing(true)
                              .margin({
                                top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                              })
                            }
                          }
                          .alignItems(HorizontalAlign.Start)
                          .width('60%')
                        }
                        .margin({
                          top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                        })
                      })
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
            .height('100%')
            .onReachEnd(async () => {
              if (this.studentScorereportArray.length > 0 && this.lastCount === 10) {
                this.endLoading = true
                const res = await yjRequest(this.context, '/getScorereportList', {
                  skip: this.studentScorereportArray.length,
                  limit: 10
                })
                this.endLoading = false
                if (res !== 'fail') {
                  const scorereportArray = JSON.parse(res).data as StudentScorereportItem[]
                  this.lastCount = scorereportArray.length
                  this.studentScorereportArray = this.studentScorereportArray.concat(scorereportArray)
                }
              }
            })
          }
          .keyboardShortcut('R', [ModifierKey.CTRL], () => {
            this.loading = true
          })
          .onRefreshing(async () => {
            this.studentScorereportArray = []
            this.lastCount = -1
            const res = await yjRequest(this.context, '/getScorereportList', {
              skip: 0,
              limit: 10
            })
            if (res !== 'fail') {
              this.studentScorereportArray = JSON.parse(res).data as StudentScorereportItem[]
              this.lastCount = this.studentScorereportArray.length
            }
            this.loading = false
          })
        }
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
      this.context.eventHub.on('refreshScorereport', async () => {
        await this.refreshType()
        this.loading = true
      })
      await this.refreshType()
      this.loading = true
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshScorereport')
    })
  }
}