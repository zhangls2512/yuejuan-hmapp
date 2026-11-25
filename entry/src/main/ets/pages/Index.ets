import { common } from '@kit.AbilityKit'
import { deviceInfo } from '@kit.BasicServicesKit'
import { fileIo } from '@kit.CoreFileKit'
import { image } from '@kit.ImageKit'
import {
  hdsMaterial,
  HdsNavigation,
  HdsNavigationTitleMode,
  HdsSideMenu,
  HdsSideMenuMainItem,
  HdsTabs,
  HdsTabsController,
  ScrollEffectType
} from '@kit.UIDesignKit'
import { getAccountInfo } from '../common/Account'
import { getPreferType } from '../common/Prefertype'
import Account from './Account'
import Class from './Class'
import Cleardata from './Cleardata'
import Exam from './Exam'
import Marktask from './Marktask'
import Me from './Me'
import Notice from './Notice'
import Onlineexam from './Onlineexam'
import Question from './Question'
import Scorereport from './Scorereport'
import Uploaderrorlog from './Uploaderrorlog'

@Entry
@ComponentV2
struct Index {
  @Provider() isShowUploaderrorlogSheet: boolean = false
  @Local type: string = ''
  @Local errorType: string = ''
  @Local errorObject: string = ''
  @Local backgroundImagePixelMap: PixelMap | undefined = undefined
  @Local preferType: SheetType = SheetType.CENTER
  @Local index: number = 0
  @Local isShowCleardataSheet: boolean = false
  @Local isShowNoticeSheet: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  controller = new HdsTabsController()

  async get() {
    this.backgroundImagePixelMap = await this.getBackgroundImage()
    await this.refreshType()
  }

  async getBackgroundImage() {
    const backgroundImagePath = this.context.filesDir + '/media/backgroundimage.png'
    const res = fileIo.accessSync(backgroundImagePath)
    if (res) {
      const backgroundImageSource = image.createImageSource(backgroundImagePath)
      const backgroundImagePixelMap = await backgroundImageSource.createPixelMap()
      await backgroundImageSource.release()
      return backgroundImagePixelMap
    }
    return
  }

  async refreshType() {
    const accountInfo = await getAccountInfo()
    if (accountInfo) {
      const type = accountInfo.type
      if (!type) {
        this.type = ''
      }
      if (type === 'admin') {
        this.type = accountInfo.schoolId ? '学校管理员' : '联考管理员'
      }
      if (type === 'teacher') {
        this.type = '老师'
      }
      if (type === 'student') {
        this.type = '学生'
      }
    }
  }

  @Builder
  tabBuilder(index: number, image: Resource, title: string) {
    Column() {
      Image(image)
        .fillColor(this.index === index ? $r('sys.color.icon_emphasize') : $r('sys.color.icon_secondary'))
        .height(24)
        .width(24)
      Text(title)
        .fontColor(this.index === index ? $r('sys.color.font_emphasize') : '')
        .fontSize($r('sys.float.ohos_id_text_size_body3'))
        .margin({
          top: 4
        })
    }
  }

  @Builder
  CleardataSheetBuilder() {
    Cleardata()
  }

  @Builder
  NoticeSheetBuilder() {
    Notice()
  }

  @Builder
  UploaderrorlogSheetBuilder() {
    Uploaderrorlog({
      errorType: this.errorType,
      errorObject: this.errorObject
    })
  }

  build() {
    Column() {
      if (deviceInfo.deviceType !== '2in1') {
        HdsTabs({
          controller: this.controller
        }) {
          TabContent() {
            HdsNavigation() {
              Me()
            }
            .hideBackButton(true)
            .mode(NavigationMode.Stack)
            .padding({
              top: 36
            })
            .recoverable(true)
            .titleBar({
              style: {
                scrollEffectOpts: {
                  scrollEffectType: ScrollEffectType.IMMERSIVE_GRADIENT_BLUR
                },
                originalStyle: {
                  contentStyle: {
                    titleStyle: {
                      mainTitleColor: $r('sys.color.font_primary')
                    }
                  }
                },
                thermoCtrl: true,
                systemMaterialEffect: {
                  materialType: hdsMaterial.MaterialType.ADAPTIVE,
                  materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
                }
              },
              content: {
                title: {
                  mainTitle: '我的'
                }
              }
            })
            .titleMode(HdsNavigationTitleMode.MINI)
          }
          .tabBar(this.tabBuilder(0, $r('app.media.me'), '我的'))
          .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
            preferType: this.preferType,
            title: {
              title: '消息通知'
            }
          })

          if (this.type === '学校管理员') {
            TabContent() {
              HdsNavigation() {
                Account()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '账号'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(1, $r('app.media.account'), '账号'))

            TabContent() {
              HdsNavigation() {
                Class()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '班级'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(2, $r('app.media.class'), '班级'))

            TabContent() {
              HdsNavigation() {
                Exam()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '考试'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(3, $r('app.media.exam'), '考试'))

            TabContent() {
              HdsNavigation() {
                Question()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '题目'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(4, $r('app.media.question'), '题目'))
          }
          if (this.type === '联考管理员') {
            TabContent() {
              HdsNavigation() {
                Account()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '账号'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(1, $r('app.media.account'), '账号'))

            TabContent() {
              HdsNavigation() {
                Exam()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '考试'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(2, $r('app.media.exam'), '考试'))

            TabContent() {
              HdsNavigation() {
                Question()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '题目'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(3, $r('app.media.question'), '题目'))
          }
          if (this.type === '老师') {
            TabContent() {
              HdsNavigation() {
                Exam()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '考试'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(1, $r('app.media.exam'), '考试'))

            TabContent() {
              HdsNavigation() {
                Marktask()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '阅卷'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(2, $r('app.media.mark'), '阅卷'))

            TabContent() {
              HdsNavigation() {
                Scorereport()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '成绩'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(3, $r('app.media.score'), '成绩'))
          }
          if (this.type === '学生') {
            TabContent() {
              HdsNavigation() {
                Scorereport()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '成绩'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(1, $r('app.media.score'), '成绩'))

            TabContent() {
              HdsNavigation() {
                Onlineexam()
                  .padding({
                    top: 56
                  })
              }
              .hideBackButton(true)
              .mode(NavigationMode.Stack)
              .padding({
                top: 36
              })
              .recoverable(true)
              .titleBar({
                content: {
                  title: {
                    mainTitle: '考试'
                  }
                }
              })
              .titleMode(HdsNavigationTitleMode.MINI)
            }
            .tabBar(this.tabBuilder(2, $r('app.media.exam'), '考试'))
          }
        }
        .barBackgroundBlurStyle(BlurStyle.Regular)
        .barFloatingStyle({
          barBottomMargin: 24,
          adaptToHandedness: true,
          thermoCtrl: true,
          systemMaterialEffect: {
            materialType: hdsMaterial.MaterialType.ADAPTIVE,
            materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
          }
        })
        .barOverlap(true)
        .barPosition(BarPosition.End)
        .barWidth(320)
        .scrollable(false)
        .onChange(index => {
          this.index = index
        })
        .onAnimationStart((index, targetIndex) => {
          if (targetIndex === 0) {
            this.context.eventHub.emit('refreshMe')
          }
          if (targetIndex === 1) {
            if (this.type === '学校管理员' || this.type === '联考管理员') {
              this.context.eventHub.emit('refreshAccount')
            }
            if (this.type === '老师') {
              this.context.eventHub.emit('refreshExam')
            }
            if (this.type === '学生') {
              this.context.eventHub.emit('refreshScorereport')
            }
          }
          if (targetIndex === 2) {
            if (this.type === '学校管理员') {
              this.context.eventHub.emit('refreshClass')
            }
            if (this.type === '联考管理员') {
              this.context.eventHub.emit('refreshExam')
            }
            if (this.type === '老师') {
              this.context.eventHub.emit('refreshMarktask')
            }
            if (this.type === '学生') {
              this.context.eventHub.emit('refreshOnlineexam')
            }
          }
          if (targetIndex === 3) {
            if (this.type === '学校管理员') {
              this.context.eventHub.emit('refreshExam')
            }
            if (this.type === '联考管理员') {
              this.context.eventHub.emit('refreshQuestion')
            }
            if (this.type === '老师') {
              this.context.eventHub.emit('refreshScoreport')
            }
          }
          if (targetIndex === 4) {
            this.context.eventHub.emit('refreshQuestion')
          }
        })
        .bindSheet(this.isShowUploaderrorlogSheet!!, this.UploaderrorlogSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          preferType: this.preferType,
          title: {
            title: '上传故障日志'
          },
          onDisappear: () => {
            this.errorType = ''
            this.errorObject = ''
          }
        })
      }
      if (deviceInfo.deviceType === '2in1') {
        Row() {
          if (!this.type) {
            HdsSideMenu({
              items: [
                new HdsSideMenuMainItem({
                  icon: $r('app.media.me_tab'),
                  label: '我的'
                })
              ],
              selectedIndex: 0,
              $selectedIndex: (index) => {
                this.index = index
              }
            })
              .padding({
                top: $r('sys.float.ohos_id_default_padding_top')
              })
              .width(240)
              .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
                preferType: this.preferType,
                title: {
                  title: '消息通知'
                }
              })
            Divider()
              .vertical(true)
            if (this.index === 0) {
              Me()
                .layoutWeight(1)
            }
          }
          if (this.type === '学校管理员') {
            HdsSideMenu({
              items: [
                new HdsSideMenuMainItem({
                  icon: $r('app.media.me_tab'),
                  label: '我的'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.account_tab'),
                  label: '账号'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.class_tab'),
                  label: '班级'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.exam_tab'),
                  label: '考试'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.question_tab'),
                  label: '题目'
                })
              ],
              selectedIndex: 0,
              $selectedIndex: (index) => {
                this.index = index
                if (index === 0) {
                  this.context.eventHub.emit('refreshMe')
                }
                if (index === 1) {
                  this.context.eventHub.emit('refreshAccount')
                }
                if (index === 2) {
                  this.context.eventHub.emit('refreshClass')
                }
                if (index === 3) {
                  this.context.eventHub.emit('refreshExam')
                }
                if (index === 4) {
                  this.context.eventHub.emit('refreshQuestion')
                }
              }
            })
              .padding({
                top: $r('sys.float.ohos_id_default_padding_top')
              })
              .width(240)
              .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
                preferType: this.preferType,
                title: {
                  title: '消息通知'
                }
              })
            Divider()
              .vertical(true)
            if (this.index === 0) {
              Me()
                .layoutWeight(1)
            }
            if (this.index === 1) {
              Account()
                .layoutWeight(1)
            }
            if (this.index === 2) {
              Class()
                .layoutWeight(1)
            }
            if (this.index === 3) {
              Exam()
                .layoutWeight(1)
            }
            if (this.index === 4) {
              Question()
                .layoutWeight(1)
            }
          }
          if (this.type === '联考管理员') {
            HdsSideMenu({
              items: [
                new HdsSideMenuMainItem({
                  icon: $r('app.media.me_tab'),
                  label: '我的'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.account_tab'),
                  label: '账号'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.exam_tab'),
                  label: '考试'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.question_tab'),
                  label: '题目'
                })
              ],
              selectedIndex: 0,
              $selectedIndex: (index) => {
                this.index = index
                if (index === 0) {
                  this.context.eventHub.emit('refreshMe')
                }
                if (index === 1) {
                  this.context.eventHub.emit('refreshAccount')
                }
                if (index === 2) {
                  this.context.eventHub.emit('refreshExam')
                }
                if (index === 3) {
                  this.context.eventHub.emit('refreshQuestion')
                }
              }
            })
              .padding({
                top: $r('sys.float.ohos_id_default_padding_top')
              })
              .width(240)
              .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
                preferType: this.preferType,
                title: {
                  title: '消息通知'
                }
              })
            Divider()
              .vertical(true)
            if (this.index === 0) {
              Me()
                .layoutWeight(1)
            }
            if (this.index === 1) {
              Account()
                .layoutWeight(1)
            }
            if (this.index === 2) {
              Exam()
                .layoutWeight(1)
            }
            if (this.index === 3) {
              Question()
                .layoutWeight(1)
            }
          }
          if (this.type === '老师') {
            HdsSideMenu({
              items: [
                new HdsSideMenuMainItem({
                  icon: $r('app.media.me_tab'),
                  label: '我的'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.exam_tab'),
                  label: '考试'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.mark_tab'),
                  label: '阅卷'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.score_tab'),
                  label: '成绩'
                })
              ],
              selectedIndex: 0,
              $selectedIndex: (index) => {
                this.index = index
                if (index === 0) {
                  this.context.eventHub.emit('refreshMe')
                }
                if (index === 1) {
                  this.context.eventHub.emit('refreshExam')
                }
                if (index === 2) {
                  this.context.eventHub.emit('refreshMarktask')
                }
                if (index === 3) {
                  this.context.eventHub.emit('refreshScoreport')
                }
              }
            })
              .padding({
                top: $r('sys.float.ohos_id_default_padding_top')
              })
              .width(240)
              .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
                preferType: this.preferType,
                title: {
                  title: '消息通知'
                }
              })
            Divider()
              .vertical(true)
            if (this.index === 0) {
              Me()
                .layoutWeight(1)
            }
            if (this.index === 1) {
              Exam()
                .layoutWeight(1)
            }
            if (this.index === 2) {
              Marktask()
                .layoutWeight(1)
            }
            if (this.index === 3) {
              Scorereport()
                .layoutWeight(1)
            }
          }
          if (this.type === '学生') {
            HdsSideMenu({
              items: [
                new HdsSideMenuMainItem({
                  icon: $r('app.media.me_tab'),
                  label: '我的'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.score_tab'),
                  label: '成绩'
                }),
                new HdsSideMenuMainItem({
                  icon: $r('app.media.exam_tab'),
                  label: '考试'
                })
              ],
              selectedIndex: 0,
              $selectedIndex: (index) => {
                this.index = index
                if (index === 0) {
                  this.context.eventHub.emit('refreshMe')
                }
                if (index === 1) {
                  this.context.eventHub.emit('refreshScorereport')
                }
                if (index === 2) {
                  this.context.eventHub.emit('refreshOnlineexam')
                }
              }
            })
              .padding({
                top: $r('sys.float.ohos_id_default_padding_top')
              })
              .width(240)
              .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
                preferType: this.preferType,
                title: {
                  title: '消息通知'
                }
              })
            Divider()
              .vertical(true)
            if (this.index === 0) {
              Me()
                .layoutWeight(1)
            }
            if (this.index === 1) {
              Scorereport()
                .layoutWeight(1)
            }
            if (this.index === 2) {
              Onlineexam()
                .layoutWeight(1)
            }
          }
        }
        .alignItems(VerticalAlign.Top)
        .bindSheet(this.isShowUploaderrorlogSheet!!, this.UploaderrorlogSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          preferType: this.preferType,
          title: {
            title: '上传故障日志'
          },
          onDisappear: () => {
            this.errorType = ''
            this.errorObject = ''
          }
        })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('sys.color.background_secondary'))
    .backgroundImage(this.backgroundImagePixelMap)
    .backgroundImageSize(ImageSize.FILL)
    .onAppear(async () => {
      this.context.eventHub.on('clearData', () => {
        if (!this.isShowCleardataSheet) {
          this.isShowCleardataSheet = true
        }
      })
      this.context.eventHub.on('notice', () => {
        if (!this.isShowNoticeSheet) {
          this.isShowNoticeSheet = true
        }
      })
      const promptAction = this.UIContext.getPromptAction()
      this.context.eventHub.on('dialog', async (title: string, message: string) => {
        await promptAction.showDialog({
          title: title,
          message: message,
          buttons: [
            {
              text: '确定',
              color: $r('sys.color.font_emphasize')
            }
          ]
        })
      })
      this.context.eventHub.on('uploadErrorLog', (errorType: string, errorObject: string) => {
        this.errorType = errorType
        this.errorObject = errorObject
        this.isShowUploaderrorlogSheet = true
      })
      this.preferType = getPreferType(this.UIContext)
      this.context.eventHub.on('refreshIndex', async () => {
        await this.get()
      })
      await this.get()
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshIndex')
      this.context.eventHub.off('uploadErrorLog')
      this.context.eventHub.off('dialog')
      this.context.eventHub.off('notice')
      this.context.eventHub.off('clearData')
    })
    .bindSheet(this.isShowCleardataSheet!!, this.CleardataSheetBuilder(), {
      preferType: this.preferType
    })
  }
}