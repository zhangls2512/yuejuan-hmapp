import { common } from '@kit.AbilityKit'
import { LengthMetrics, LoadingDialog, promptAction } from '@kit.ArkUI'
import { getAccountInfo } from '../common/Account'
import { getPreferType } from '../common/Prefertype'
import { yjRequest } from '../common/Request'
import { getDateStringFromTimeStamp } from '../common/Stringformat'
import Answerimage from './Answerimage'
import Knowledgepoint from './Knowledgepoint'
import Multiplesubjectscorelist from './Multiplesubjectscorelist'
import Scorelist from './Scorelist'
import Studentquestion from './Studentquestion'
import Teacherquestion from './Teacherquestion'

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

interface SchoolClass {
  school: SchoolClassItem[],
  class: SchoolClassItem[]
}

interface SchoolClassItem {
  id: string,
  name: string
}

interface TeacherScorereportItem {
  id: string,
  name: string,
  subject: string,
  examName: string,
  examType: string,
  createTime: number,
  averageScore: number,
  scoreStandardDeviation: number,
  discrimination: number,
  question: TeacherQuestionItem[],
  knowledgepoint: KnowledgepointItem[],
  student: TeacherStudentItem[]
}

export interface TeacherStudentItem {
  account: string,
  name: string,
  totalScoreWithExtra: number,
  totalScoreWithoutExtra: number,
  extraTotalScore: number,
  fuScore?: number,
  level?: string,
  jointRank: number,
  schoolRank?: number,
  classRank?: number,
  subject: TeacherStudentItem[]
}

export interface TeacherQuestionItem {
  name: string,
  averageScore: number,
  scoringRate: number,
  scoreStandardDeviation: number,
  discrimination: number
}

export interface StudentQuestionItem {
  questionName: string,
  answer?: string,
  correctAnswer?: string,
  score: number,
  totalScore: number
}

export interface KnowledgepointItem {
  name: string,
  questionName: string[],
  scoringRate: number
}

@ComponentV2
export default struct Scorereport {
  @Local isShowTeacherquestionSheet: boolean = false
  @Local isShowStudentquestionSheet: boolean = false
  @Local isShowAnswerimageSheet: boolean = false
  @Local isShowKnowledgepointSheet: boolean = false
  @Local isShowScorelistSheet: boolean = false
  @Local isShowMultiplesubjectscorelistSheet: boolean = false
  @Local preferType: SheetType = SheetType.CENTER
  @Local studentScorereportArray: StudentScorereportItem[] = []
  @Local teacherScorereportArray: TeacherScorereportItem[] = []
  @Local loading: boolean = false
  @Local endLoading: boolean = false
  @Local type: string = ''
  @Local reportType: string = 'joint'
  @Local schoolArray: SchoolClassItem[] = []
  @Local classArray: SchoolClassItem[] = []
  @Local schoolId: string = ''
  @Local classId: string = ''
  @Local subject: string = ''
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  scorereportId = ''
  teacherQuestion: TeacherQuestionItem[] = []
  knowledgepoint: KnowledgepointItem[] = []
  knowledgepointTitle = ''
  student: TeacherStudentItem[] = []
  studentAccount = ''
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
      this.type = accountInfo.type
      if (accountInfo.type === 'teacher') {
        this.dialogControllerProgress.open()
        const res = await yjRequest(this.context, '/getSchoolOrClassList')
        this.dialogControllerProgress.close()
        if (res !== 'fail') {
          const schoolclass = JSON.parse(res).data as SchoolClass
          this.schoolArray = schoolclass.school
          this.classArray = schoolclass.class
          if (schoolclass.school.length > 0) {
            this.schoolId = schoolclass.school[0].id
          }
          if (schoolclass.class.length > 0) {
            this.classId = schoolclass.class[0].id
          }
        }
      }
    }
  }

  @Builder
  TeacherquestionSheetBuilder() {
    Teacherquestion({
      scorereportId: this.scorereportId,
      question: this.teacherQuestion
    })
  }

  @Builder
  StudentquestionSheetBuilder() {
    Studentquestion({
      scorereportId: this.scorereportId
    })
  }

  @Builder
  AnswerimageSheetBuilder() {
    Answerimage({
      scorereportId: this.scorereportId,
      studentAccount: this.studentAccount,
      name: this.name
    })
  }

  @Builder
  KnowledgepointSheetBuilder() {
    Knowledgepoint({
      knowledgepoint: this.knowledgepoint
    })
  }

  @Builder
  ScorelistSheetBuilder() {
    Scorelist({
      scorereportId: this.scorereportId,
      student: this.student,
      name: this.name
    })
  }

  @Builder
  MultiplesubjectscorelistSheetBuilder() {
    Multiplesubjectscorelist({
      scorereportId: this.scorereportId,
      student: this.student
    })
  }

  build() {
    Scroll() {
      Column() {
        if (this.type === 'teacher') {
          Row() {
            Text('类型')
              .fontWeight(FontWeight.Medium)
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
              Row() {
                Radio({
                  value: 'joint',
                  group: '类型'
                })
                  .checked(this.reportType === 'joint')
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                  })
                  .onChange(selected => {
                    if (selected) {
                      this.reportType = 'joint'
                    }
                  })
                Text('联考')
              }

              Row() {
                Radio({
                  value: 'school',
                  group: '类型'
                })
                  .checked(this.reportType === 'school')
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                  })
                  .onChange(selected => {
                    if (selected) {
                      this.reportType = 'school'
                    }
                  })
                Text('学校')
              }

              Row() {
                Radio({
                  value: 'class',
                  group: '类型'
                })
                  .checked(this.reportType === 'class')
                  .margin({
                    right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                  })
                  .onChange(selected => {
                    if (selected) {
                      this.reportType = 'class'
                    }
                  })
                Text('班级')
              }
            }
            .layoutWeight(1)
          }
          .bindSheet(this.isShowTeacherquestionSheet!!, this.TeacherquestionSheetBuilder(), {
            preferType: this.preferType,
            title: {
              title: '小题分析'
            },
            onDisappear: () => {
              this.scorereportId = ''
              this.teacherQuestion = []
            }
          })

          if (this.reportType === 'school' && this.schoolArray.length > 0) {
            Row() {
              Text('学校')
                .fontWeight(FontWeight.Medium)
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
                ForEach(this.schoolArray, (item: SchoolClassItem) => {
                  Row() {
                    Radio({
                      value: item.id,
                      group: '学校'
                    })
                      .checked(this.schoolId === item.id)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                      })
                      .onChange(selected => {
                        if (selected) {
                          this.schoolId = item.id
                        }
                      })
                    Text(item.name)
                      .enableAutoSpacing(true)
                  }
                })
              }
              .layoutWeight(1)
            }
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_m')
            })
          }
          if (this.reportType === 'class' && this.classArray.length > 0) {
            Row() {
              Text('班级')
                .fontWeight(FontWeight.Medium)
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
                ForEach(this.classArray, (item: SchoolClassItem) => {
                  Row() {
                    Radio({
                      value: item.id,
                      group: '班级'
                    })
                      .checked(this.classId === item.id)
                      .margin({
                        right: $r('sys.float.ohos_id_elements_margin_horizontal_s')
                      })
                      .onChange(selected => {
                        if (selected) {
                          this.classId = item.id
                        }
                      })
                    Text(item.name)
                      .enableAutoSpacing(true)
                  }
                })
              }
              .layoutWeight(1)
            }
            .margin({
              top: $r('sys.float.ohos_id_elements_margin_vertical_m')
            })
          }
        }
        Row() {
          Text('科目')
            .fontWeight(FontWeight.Medium)
            .margin({
              right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
            })
          TextInput({
            placeholder: '请输入科目',
            text: this.subject!!
          })
            .enableAutoSpacing(true)
            .layoutWeight(1)
        }
        .margin({
          top: this.type === 'teacher' ? $r('sys.float.ohos_id_elements_margin_vertical_m') : 0
        })

        Button('搜索')
          .margin({
            bottom: $r('sys.float.ohos_id_elements_margin_vertical_l'),
            top: $r('sys.float.ohos_id_elements_margin_vertical_l')
          })
          .width('100%')
          .onClick(async () => {
            if (this.type === 'teacher' && !this.subject) {
              await promptAction.openToast({
                message: '请输入科目'
              })
              return
            }
            this.loading = true
          })
        if (this.type === 'teacher') {
          Refresh({
            refreshing: $$this.loading
          }) {
            List() {
              if (this.teacherScorereportArray.length === 0 && !this.loading) {
                ListItem() {
                  Text('无数据')
                }
                .width('100%')
              }
              ForEach(this.teacherScorereportArray, (item: TeacherScorereportItem, index) => {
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

                    Text() {
                      Span('平均分：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(item.averageScore))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Text() {
                      Span('标准差：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(item.scoreStandardDeviation))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    Text() {
                      Span('区分度：')
                        .fontWeight(FontWeight.Medium)
                      Span(String(item.discrimination))
                    }
                    .margin({
                      top: $r('sys.float.ohos_id_elements_margin_vertical_m')
                    })

                    if (item.subject !== '多学科') {
                      Row() {
                        Text('小题分析')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(() => {
                            this.scorereportId = item.id
                            this.teacherQuestion = item.question
                            this.isShowTeacherquestionSheet = true
                          })
                        Text('|')
                          .fontColor($r('sys.color.font_tertiary'))
                          .textAlign(TextAlign.Center)
                          .width('5%')
                        Text('知识点分析')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(() => {
                            this.knowledgepoint = item.knowledgepoint
                            this.knowledgepointTitle = '知识点分析'
                            this.isShowKnowledgepointSheet = true
                          })
                        Text('|')
                          .fontColor($r('sys.color.font_tertiary'))
                          .textAlign(TextAlign.Center)
                          .width('5%')
                        Text('成绩单')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(() => {
                            this.scorereportId = item.id
                            this.student = item.student
                            this.name = item.examName + '（' + item.subject + '）原卷'
                            this.isShowScorelistSheet = true
                          })
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                      })
                      .width('100%')
                    }
                    if (item.subject === '多学科') {
                      Row() {
                        Text('成绩单')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .onClick(() => {
                            this.scorereportId = item.id
                            this.student = item.student
                            this.isShowMultiplesubjectscorelistSheet = true
                          })
                      }
                      .justifyContent(FlexAlign.Center)
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                      })
                      .width('100%')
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
              if (this.teacherScorereportArray.length > 0 && this.lastCount === 10) {
                this.endLoading = true
                if (!this.subject) {
                  await promptAction.openToast({
                    message: '请输入科目'
                  })
                  this.endLoading = false
                  return
                }
                const res = await yjRequest(this.context, '/getScorereportList', {
                  type: this.reportType,
                  id: this.reportType === 'school' ? this.schoolId : this.reportType === 'class' ? this.classId : '',
                  subject: this.subject,
                  skip: this.teacherScorereportArray.length,
                  limit: 10
                })
                this.endLoading = false
                if (res !== 'fail') {
                  const scorereportArray = JSON.parse(res).data as TeacherScorereportItem[]
                  this.lastCount = scorereportArray.length
                  this.teacherScorereportArray = this.teacherScorereportArray.concat(scorereportArray)
                }
              }
            })
            .bindSheet(this.isShowMultiplesubjectscorelistSheet!!, this.MultiplesubjectscorelistSheetBuilder(), {
              preferType: this.preferType,
              title: {
                title: '成绩单'
              },
              onDisappear: () => {
                this.scorereportId = ''
                this.student = []
              }
            })
          }
          .keyboardShortcut('R', [ModifierKey.CTRL], () => {
            this.loading = true
          })
          .layoutWeight(1)
          .onRefreshing(async () => {
            if (!this.subject) {
              await promptAction.openToast({
                message: '请输入科目'
              })
              this.loading = false
              return
            }
            this.teacherScorereportArray = []
            this.lastCount = -1
            const res = await yjRequest(this.context, '/getScorereportList', {
              type: this.reportType,
              id: this.reportType === 'school' ? this.schoolId : this.reportType === 'class' ? this.classId : '',
              subject: this.subject,
              skip: 0,
              limit: 10
            })
            if (res !== 'fail') {
              this.teacherScorereportArray = JSON.parse(res).data as TeacherScorereportItem[]
              this.lastCount = this.teacherScorereportArray.length
            }
            this.loading = false
          })
          .bindSheet(this.isShowScorelistSheet!!, this.ScorelistSheetBuilder(), {
            preferType: this.preferType,
            title: {
              title: '成绩单'
            },
            onDisappear: () => {
              this.scorereportId = ''
              this.student = []
              this.name = ''
            }
          })
        }
        if (this.type === 'student') {
          Refresh({
            refreshing: $$this.loading
          }) {
            List() {
              if (this.studentScorereportArray.length === 0 && !this.loading) {
                ListItem() {
                  Text('无数据')
                }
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
                      Row() {
                        Text('原卷')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(() => {
                            this.scorereportId = item.id
                            this.name = item.examName + '（' + item.subject + '）原卷'
                            this.isShowAnswerimageSheet = true
                          })
                        Text('|')
                          .fontColor($r('sys.color.font_tertiary'))
                          .textAlign(TextAlign.Center)
                          .width('5%')
                        Text('小题作答情况')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(() => {
                            this.scorereportId = item.id
                            this.isShowStudentquestionSheet = true
                          })
                        Text('|')
                          .fontColor($r('sys.color.font_tertiary'))
                          .textAlign(TextAlign.Center)
                          .width('5%')
                        Text('知识点掌握情况')
                          .fontColor($r('sys.color.font_emphasize'))
                          .fontWeight(FontWeight.Medium)
                          .textAlign(TextAlign.Center)
                          .width('30%')
                          .onClick(async () => {
                            this.dialogControllerProgress.open()
                            const res = await yjRequest(this.context, '/getStudentKnowledgepointList', {
                              id: item.id
                            })
                            this.dialogControllerProgress.close()
                            if (res !== 'fail') {
                              this.knowledgepoint = JSON.parse(res).data as KnowledgepointItem[]
                              this.knowledgepointTitle = '知识点掌握情况'
                              this.isShowKnowledgepointSheet = true
                            }
                          })
                      }
                      .margin({
                        top: $r('sys.float.ohos_id_elements_margin_vertical_l')
                      })
                      .width('100%')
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
                  subject: this.subject,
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
          .layoutWeight(1)
          .onRefreshing(async () => {
            this.studentScorereportArray = []
            this.lastCount = -1
            const res = await yjRequest(this.context, '/getScorereportList', {
              subject: this.subject,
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
        Row()
          .bindSheet(this.isShowAnswerimageSheet!!, this.AnswerimageSheetBuilder(), {
            preferType: this.preferType,
            title: {
              title: '原卷'
            },
            onDisappear: () => {
              this.scorereportId = ''
              this.studentAccount = ''
              this.name = ''
            }
          })
      }
      .alignItems(HorizontalAlign.Start)
      .bindSheet(this.isShowStudentquestionSheet!!, this.StudentquestionSheetBuilder(), {
        preferType: this.preferType,
        title: {
          title: '小题作答情况'
        },
        onDisappear: () => {
          this.scorereportId = ''
        }
      })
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
        if (this.type === 'student') {
          this.loading = true
        }
      })
      await this.refreshType()
      if (this.type === 'student') {
        this.loading = true
      }
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshScorereport')
    })
    .bindSheet(this.isShowKnowledgepointSheet!!, this.KnowledgepointSheetBuilder(), {
      preferType: this.preferType,
      title: {
        title: this.knowledgepointTitle
      },
      onDisappear: () => {
        this.knowledgepoint = []
        this.knowledgepointTitle = ''
      }
    })
  }
}