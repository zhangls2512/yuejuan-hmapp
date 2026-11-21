import { common } from '@kit.AbilityKit'
import { LengthMetrics, LoadingDialog, uiMaterial, window } from '@kit.ArkUI'
import { deviceInfo } from '@kit.BasicServicesKit'
import { hdsEffect } from '@kit.UIDesignKit'
import { getTransparentImageDataurl, saveImageDataurl } from '../common/File'
import { yjRequest, yjRequestStream } from '../common/Request'

interface Marktask {
  answerImage: string[],
  marklogList: MarklogItem[],
  consistencyCheck: boolean
}

interface MarklogItem {
  id: string,
  questionName: string,
  stepScore: number[][]
}

interface MarkItem {
  stepScore: number[],
  excellent: boolean,
  typicalMistake: boolean,
  doubtful: boolean
}

interface HistoryMarklogItem {
  id: string,
  questionName: string,
  totalScore: number,
  doubtful: boolean
}

interface HistoryMarklogInfo {
  answerImage: string[],
  traceImage: string[],
  marklogList: HistoryMarklogListItem[]
}

interface HistoryMarklogListItem {
  id: string,
  questionName: string,
  stepScore: number[][],
  markStepScore: number[],
  excellent: boolean,
  typicalMistake: boolean,
  doubtful: boolean
}

@ComponentV2
export default struct Mark {
  @Consumer() isShowMarkSheet: boolean = false
  @Param examId: string = ''
  @Param subjectName: string = ''
  @Param type: string = ''
  @Param markGroupNames: string[] = []
  @Local showHistoryMarklog: boolean = false
  @Local markGroupName: string = ''
  @Local finished: number = 0
  @Local quota: number = 0
  @Local huiping: boolean = false
  @Local answerImage: string[] = []
  @Local traceImage: string[] = []
  @Local marklogList: MarklogItem[] = []
  @Local consistencyCheck: boolean = false
  @Local markList: MarkItem[] = []
  @Local historyMarklogList: HistoryMarklogItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  lastCount = -1
  dialogControllerProgress = new CustomDialogController({
    builder: LoadingDialog({
      content: '请求中...'
    })
  })

  async getMarkTask() {
    this.finished = 0
    this.quota = 0
    this.huiping = false
    this.answerImage = []
    this.traceImage = []
    this.marklogList = []
    this.markList = []
    this.consistencyCheck = false
    this.dialogControllerProgress.open()
    const finishedres = await yjRequest(this.context, '/getHistoryMarklogCount', {
      id: this.examId,
      subject: this.subjectName,
      name: this.markGroupName,
      type: this.type
    })
    if (finishedres !== 'fail') {
      this.finished = JSON.parse(finishedres).count as number
      const quotares = await yjRequest(this.context, '/getMarkTaskQuota', {
        id: this.examId,
        subject: this.subjectName,
        name: this.markGroupName,
        type: this.type
      })
      if (quotares !== 'fail') {
        this.quota = JSON.parse(quotares).quota as number
        const marktaskres = await yjRequestStream(this.context, '/getMarkTask', {
          id: this.examId,
          subject: this.subjectName,
          name: this.markGroupName,
          type: this.type
        })
        if (marktaskres !== 'fail') {
          const marktask = JSON.parse(marktaskres).data as Marktask
          this.answerImage = marktask.answerImage
          this.marklogList = marktask.marklogList
          this.markList = marktask.marklogList.map(item => {
            return {
              stepScore: item.stepScore.map(i => i[i.length - 1]),
              excellent: false,
              typicalMistake: false,
              doubtful: false
            } as MarkItem
          })
          this.consistencyCheck = marktask.consistencyCheck
        }
      }
    }
    this.dialogControllerProgress.close()
  }

  @Builder
  HistoryMarklogBuilder() {
    Scroll() {
      Column() {
        Row() {
          Text('题号')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .width('20%')
          Blank()
            .width('5%')
          Text('分数')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .width('20%')
          Blank()
            .width('5%')
          Text('存疑')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .width('20%')
        }
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })

        Refresh({
          refreshing: $$this.loading
        }) {
          List() {
            if (this.historyMarklogList.length === 0 && !this.loading) {
              ListItem() {
                Text('无数据')
              }
              .width('100%')
            }
            ForEach(this.historyMarklogList, (item: HistoryMarklogItem, index) => {
              ListItem() {
                Row() {
                  Text(item.questionName)
                    .enableAutoSpacing(true)
                    .textAlign(TextAlign.Center)
                    .width('20%')
                  Blank()
                    .width('5%')
                  Text(String(item.totalScore))
                    .textAlign(TextAlign.Center)
                    .width('20%')
                  Blank()
                    .width('5%')
                  Text(item.doubtful ? '是' : '否')
                    .textAlign(TextAlign.Center)
                    .width('20%')
                  Blank()
                    .width('5%')
                  Button('回评')
                    .width('20%')
                    .onClick(async () => {
                      this.dialogControllerProgress.open()
                      const marklogres = await yjRequestStream(this.context, '/getHistoryMarklogInfo', {
                        id: item.id
                      })
                      this.dialogControllerProgress.close()
                      if (marklogres !== 'fail') {
                        const markloginfo = JSON.parse(marklogres).data as HistoryMarklogInfo
                        this.answerImage = markloginfo.answerImage
                        this.traceImage = markloginfo.traceImage
                        this.marklogList = markloginfo.marklogList
                        this.markList = markloginfo.marklogList.map(item => {
                          return {
                            stepScore: item.markStepScore,
                            excellent: item.excellent,
                            typicalMistake: item.typicalMistake,
                            doubtful: item.doubtful
                          } as MarkItem
                        })
                        this.consistencyCheck = false
                        this.huiping = true
                        this.showHistoryMarklog = false
                      }
                    })
                }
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
          }
          .onReachEnd(async () => {
            if (this.historyMarklogList.length > 0 && this.lastCount === 10) {
              this.endLoading = true
              const res = await yjRequest(this.context, '/getHistoryMarklogList', {
                id: this.examId,
                subject: this.subjectName,
                name: this.markGroupName,
                type: this.type,
                skip: this.historyMarklogList.length,
                limit: 10
              })
              this.endLoading = false
              if (res !== 'fail') {
                const historyMarklogArray = JSON.parse(res).data as HistoryMarklogItem[]
                this.lastCount = historyMarklogArray.length
                this.historyMarklogList = this.historyMarklogList.concat(historyMarklogArray)
              }
            }
          })
        }
        .keyboardShortcut('R', [ModifierKey.CTRL], () => {
          this.loading = true
        })
        .layoutWeight(1)
        .onRefreshing(async () => {
          this.historyMarklogList = []
          this.lastCount = -1
          const res = await yjRequest(this.context, '/getHistoryMarklogList', {
            id: this.examId,
            subject: this.subjectName,
            name: this.markGroupName,
            type: this.type,
            skip: 0,
            limit: 10
          })
          if (res !== 'fail') {
            this.historyMarklogList = JSON.parse(res).data as HistoryMarklogItem[]
            this.lastCount = this.historyMarklogList.length
          }
          this.loading = false
        })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .padding({
      bottom: $r('sys.float.ohos_id_default_padding_bottom_fixed'),
      left: $r('sys.float.ohos_id_elements_margin_horizontal_l'),
      right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
    })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Image($r('app.media.back'))
          }
          .bindTips('返回')
          .borderRadius(20)
          .height(40)
          .hitTestBehavior(HitTestMode.Block)
          .margin({
            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
          })
          .padding(11)
          .stateStyles({
            normal: {
              .backgroundColor($r('sys.color.interactive_hover'))
            },
            pressed: {
              .backgroundColor($r('sys.color.interactive_pressed'))
            }
          })
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({
              sourceType: hdsEffect.PointLightSourceType.SOFT,
              illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER_CONTENT
            })
            .buildEffect())
          .width(40)
          .onClick(() => {
            this.isShowMarkSheet = false
          })

          Select(this.markGroupNames.map((item): SelectOption => {
            return {
              value: item
            }
          }))
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
            .selected(this.markGroupNames.indexOf(this.markGroupName))
            .value(this.markGroupName)
            .onSelect(async (index) => {
              this.markGroupName = this.markGroupNames[index]
              await this.getMarkTask()
            })
          Text('已阅量/任务量')
            .fontWeight(FontWeight.Medium)
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
          Text(this.finished + '/' + this.quota)
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
          Blank()
          if (this.huiping) {
            Text('继续阅卷')
              .fontColor($r('sys.color.font_emphasize'))
              .margin({
                right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
              })
              .onClick(async () => {
                this.huiping = false
                await this.getMarkTask()
              })
          }
          Text('阅卷记录')
            .fontColor($r('sys.color.font_emphasize'))
            .onClick(() => {
              this.showHistoryMarklog = true
              this.loading = true
            })
        }
        .width('100%')

        Row() {
          List() {
            ForEach(this.answerImage, (item: string, index) => {
              ListItem() {
                Stack() {
                  if (!item) {
                    Image($r('app.media.noimage'))
                  }
                  if (item) {
                    Image(item)
                    if (this.traceImage.length > 0) {
                      Image(this.traceImage[index])
                    }
                  }
                }
                .alignContent(Alignment.TopStart)
                .syncLoad(false)
                .onClick(async () => {
                  if (item) {
                    await saveImageDataurl(this.context, item)
                  }
                })
              }
            })
          }
          .width('60%')

          Blank()
            .width('5%')
          Column() {
            List() {
              ForEach(this.marklogList, (item: MarklogItem, index) => {
                ListItem() {
                  Column() {
                    Text(item.questionName)
                      .fontWeight(FontWeight.Medium)
                      .margin({
                        top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    ForEach(item.stepScore, (stepScoreItem: number[], stepScoreIndex) => {
                      Row() {
                        Text('步骤' + String(stepScoreIndex + 1))
                          .enableAutoSpacing(true)
                          .margin({
                            right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                          })
                        Flex({
                          wrap: FlexWrap.Wrap,
                          space: {
                            main: LengthMetrics.vp(8),
                            cross: LengthMetrics.vp(8)
                          }
                        }) {
                          ForEach(stepScoreItem, (stepScore: number) => {
                            Row() {
                              Radio({
                                value: String(stepScore),
                                group: item.id + stepScoreIndex
                              })
                                .checked(this.markList[index].stepScore[stepScoreIndex] === stepScore)
                                .margin({
                                  right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                                })
                                .onChange(selected => {
                                  if (selected) {
                                    this.markList[index].stepScore[stepScoreIndex] = stepScore
                                  }
                                })
                              Text(String(stepScore))
                            }
                          })
                        }
                        .layoutWeight(1)
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                      })
                    })
                    Row() {
                      Text('优秀')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].excellent!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Row() {
                      Text('错误')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].typicalMistake!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Row() {
                      Text('存疑')
                        .margin({
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                      Toggle({
                        type: ToggleType.Switch,
                        isOn: this.markList[index].doubtful!!
                      })
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })
                  }
                  .alignItems(HorizontalAlign.Start)
                }
                .margin({
                  top: index === 0 ? 0 : $r('sys.float.ohos_id_elements_margin_vertical_m')
                })

                ListItem() {
                  Row() {
                    Button('提交')
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                      })
                      .onClick(async () => {
                        if (this.traceImage.length === 0) {
                          for (let i = 0; i < this.answerImage.length; i++) {
                            const item = this.answerImage[i]
                            const image = await getTransparentImageDataurl(item)
                            this.traceImage.push(image)
                          }
                        }
                        for (let i = 0; i < this.markList.length; i++) {
                          const item = this.markList[i]
                          this.dialogControllerProgress.open()
                          const res = await yjRequest(this.context, '/submitMarkTask', {
                            id: this.marklogList[i].id,
                            stepScore: item.stepScore,
                            traceImage: this.traceImage,
                            excellent: item.excellent,
                            typicalMistake: item.typicalMistake,
                            doubtful: item.doubtful,
                            consistencyCheck: this.consistencyCheck
                          })
                          this.dialogControllerProgress.close()
                          if (res !== 'fail') {
                            await this.getMarkTask()
                          }
                        }
                      })
                    Button('提交问题卷')
                      .role(ButtonRole.ERROR)
                      .onClick(async () => {
                        const promptAction = this.UIContext.getPromptAction()
                        const data = await promptAction.showDialog({
                          title: '提示',
                          message: '提交成功后，该作答交由考试管理员或科组长或题组长处理。确定提交？',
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
                          for (let i = 0; i < this.marklogList.length; i++) {
                            const item = this.marklogList[i]
                            this.dialogControllerProgress.open()
                            const res = await yjRequest(this.context, '/newQuestionMarklog', {
                              id: item.id,
                              reason: '其他'
                            })
                            this.dialogControllerProgress.close()
                            if (res !== 'fail') {
                              await promptAction.openToast({
                                message: '提交成功'
                              })
                              await this.getMarkTask()
                            }
                          }
                        }
                      })
                  }
                }
                .margin({
                  top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                })
              })
            }
          }
          .width('35%')
        }
        .layoutWeight(1)
        .margin({
          top: $r('sys.float.ohos_id_elements_margin_vertical_l')
        })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .height('100%')
    .padding($r('sys.float.ohos_id_elements_margin_vertical_l'))
    .onAppear(async () => {
      const lastWindow = await window.getLastWindow(this.context)
      lastWindow.setWindowDecorVisible(false)
      if (deviceInfo.deviceType !== '2in1') {
        await lastWindow.setSpecificSystemBarEnabled('status', false, true)
        await lastWindow.setPreferredOrientation(window.Orientation.LANDSCAPE)
      }
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(false, false, false)
      }
      this.markGroupName = this.markGroupNames[0]
      await this.getMarkTask()
    })
    .onDisAppear(async () => {
      const lastWindow = await window.getLastWindow(this.context)
      if (deviceInfo.deviceType !== '2in1') {
        await lastWindow.setPreferredOrientation(window.Orientation.PORTRAIT)
        await lastWindow.setSpecificSystemBarEnabled('status', true, true)
      }
      if (deviceInfo.deviceType === '2in1') {
        lastWindow.setWindowTitleButtonVisible(true, true, true)
      }
      lastWindow.setWindowDecorVisible(true)
    })
    .bindSheet(this.showHistoryMarklog!!, this.HistoryMarklogBuilder(), {
      preferType: SheetType.SIDE,
      title: {
        title: '阅卷记录'
      },
      systemMaterial: new uiMaterial.ImmersiveMaterial({
        style: uiMaterial.ImmersiveStyle.REGULAR
      })
    })
  }
}