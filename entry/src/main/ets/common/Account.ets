import { promptAction } from '@kit.ArkUI'
import { appAccount } from '@kit.BasicServicesKit'

export interface AccountInfo {
  path: string,
  account: string,
  name: string,
  schoolId: string,
  schoolName: string,
  type: string
}

let globalAuthorization: string | undefined = undefined
let globalAccountInfo: AccountInfo | undefined = undefined

export async function setAccount(authorization: string, info: string) {
  const appAccountManager = appAccount.createAppAccountManager()
  try {
    await appAccountManager.createAccount('default', {
      customData: {
        info: info
      }
    })
    await appAccountManager.setCredential('default', 'authorization', authorization)
    globalAuthorization = authorization
    globalAccountInfo = JSON.parse(info)
  } catch (err) {
    await promptAction.openToast({
      message: '发生错误，错误码：' + err.code + (err.message ? '，错误信息：' + err.message : '')
    })
  }
}

export async function getAccountAuthorization() {
  if (globalAuthorization === undefined) {
    await getAccountInfo()
  }
  return globalAuthorization ?? ''
}

export async function getAccountInfo() {
  if (!globalAccountInfo) {
    const appAccountManager = appAccount.createAppAccountManager()
    try {
      globalAuthorization = await appAccountManager.getCredential('default', 'authorization')
      globalAccountInfo = JSON.parse(appAccountManager.getCustomDataSync('default', 'info'))
    } catch {
      globalAuthorization = ''
      globalAccountInfo = {
        path: '',
        account: '',
        name: '',
        schoolId: '',
        schoolName: '',
        type: ''
      }
    }
  }
  return globalAccountInfo ?? {
    path: '',
    account: '',
    name: '',
    schoolId: '',
    schoolName: '',
    type: ''
  }
}

export async function removeAccount() {
  const appAccountManager = appAccount.createAppAccountManager()
  await appAccountManager.removeAccount('default')
  globalAuthorization = ''
  globalAccountInfo = {
    path: '',
    account: '',
    name: '',
    schoolId: '',
    schoolName: '',
    type: ''
  }
}