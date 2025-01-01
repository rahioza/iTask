//
//  AppDelegate.swift
//  iTask
//
//  Created by Intelli on 2019-08-19.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import Contacts
import SwiftyJSON
import UserNotifications
import Firebase

var appDelegate: AppDelegate = UIApplication.shared.delegate as! AppDelegate

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    var window: UIWindow?
    var EmailContacts : [CNContact] = []
    var ContactEmailIds : [String] = []
    var UserId : String = ""
    var UserEmail : String = ""
    var deviceToken : String = ""
    var ProjectPermission : [String:JSON] = [:]
    var SubProjectPermission : [String:JSON] = [:]
    var TaskPermission : [String:JSON] = [:]
    var arNotificationSettings: [clsNotificationOption] = []
    var arAllTimeZonesList : [String] = []
    var DefaultReminderOption : String = ""
    var RemindViaMobilePush : Int = 0
    var RemindViaDesktopPush : Int = 0
    var RemindViaEmail : Int = 0
    var arFlagged : [String] = []
    var arRepeatOptions : [String] = []
    var arReminderOptions : [String] = []
    var arTags : [clsTags] = []
    var arDashboardTags : [clsTags] = []
    var arProjectsWithChildrenForAddTask : [clsProject] = []
    var LoggedInUserName : String = ""
    
    //MARK:- Shared Delegate
    class func sharedDelegate() -> AppDelegate
    {
        return appDelegate
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
           
        FirebaseApp.configure()
        UITextField.appearance(whenContainedInInstancesOf: [UISearchBar.self]).backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
        
          self.arFlagged.append("Priority 1")
          self.arFlagged.append("Priority 2")
          self.arFlagged.append("Priority 3")
          self.arFlagged.append("Priority 4")
          
          self.arRepeatOptions.append("Never")
          self.arRepeatOptions.append("Every Day")
          self.arRepeatOptions.append("Every Week")
          self.arRepeatOptions.append("Every 2 Weeks")
          self.arRepeatOptions.append("Every Month")
                 
          self.arReminderOptions.append("None")
          self.arReminderOptions.append("At time of event")
          self.arReminderOptions.append("5 minutes before")
          self.arReminderOptions.append("10 minutes before")
          self.arReminderOptions.append("15 minutes before")
          self.arReminderOptions.append("30 minutes before")
          self.arReminderOptions.append("1 hour before")
          self.arReminderOptions.append("2 hours before")
          self.arReminderOptions.append("3 hours before")
          self.arReminderOptions.append("1 day before")
          self.arReminderOptions.append("2 days before")
          self.arReminderOptions.append("3 days before")
          self.arReminderOptions.append("1 week before")
                
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.shouldShowToolbarPlaceholder = false
        //IQKeyboardManager.shared.toolbarPreviousNextAllowedClasses.append(UIView.self)
      //  IQKeyboardManager.shared.previousNextDisplayMode = .alwaysShow
        //IQKeyboardManager.shared().disabledToolbarClasses = [DashBoardVC.self]
        
        self.askForContactPermission()
       // _ = DbOperations.shared.createDatabase()
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        self.UserId = CommonUtility.shared.getUserId()
        self.UserEmail = CommonUtility.shared.getUserEmail()
        self.deviceToken = CommonUtility.shared.getAPNsDeviceToken()
        self.configureNotification()
        
        self.setAppRoot()
        return true
    }
    
    func setAppRoot()
    {
        if(self.UserId == "")
        {
            let vc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "LoginVC") as! LoginVC
           // let vc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SignUpSuccessVC")
            let NavVc = UINavigationController(rootViewController: vc)
            NavVc.isNavigationBarHidden = true
            self.window?.rootViewController = NavVc
        }
        else
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "DashBoardVC") as! DashBoardVC
            let NavVc = UINavigationController(rootViewController: vc)
            NavVc.isNavigationBarHidden = true
            self.window?.rootViewController = NavVc
        }
        self.window?.makeKeyAndVisible()
        CommonUtility.shared.setStatusBarAppearance()
    }
    
    
   // MARK:- Notification methods
    
    func configureNotification()
    {
        if #available(iOS 10.0, *) {
            
            UIApplication.shared.registerForRemoteNotifications()
            let center  = UNUserNotificationCenter.current()
            center.delegate = self
            center.requestAuthorization(options: [.sound, .alert, .badge]) { (granted, error) in
                if granted {
//                    DispatchQueue.main.async(execute: {
//                        UIApplication.shared.registerForRemoteNotifications()
//                    })
                }
            }
        }
        else {
            UIApplication.shared.registerUserNotificationSettings(UIUserNotificationSettings(types: [.sound, .alert, .badge], categories: nil))
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data)
    {
        let deviceTokenString = deviceToken.reduce("", {$0 + String(format: "%02X", $1)})
        print("APNs device token: \(deviceTokenString)")
        self.deviceToken = deviceTokenString
        CommonUtility.shared.setAPNsDeviceToken(str: deviceTokenString)
        self.CallUpdateUserToken(deviceToken: self.deviceToken, oldToken : "")
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notification with error : \(error.localizedDescription)")
    }
    
    
    func CallUpdateUserToken(deviceToken : String, oldToken : String)
   {
       if(self.UserId != "")
       {
           var params : [String : Any] = [SetUserTokenKey.keyDeviceToken : deviceToken]
           if(oldToken != "")
           {
                params[SetUserTokenKey.keyOldDeviceToken] = oldToken
           }
           NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_device_token_api, parameters: params) { (response) in
           
               if (response.error == nil)
               {
                   if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                   {
                   }
                   else
                   {
                       CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                   }
               }
               else
               {
                    CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
               }
           }
       }
   }
    

    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
    
    func presentAlert()
    {
        let alert = UIAlertController(title: "Permission to Contacts", message: "Contacts Permission is denied. Please turn it on from Settings.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Go to Settings", style: .default) { _ in
            let url = URL(string: UIApplication.openSettingsURLString)!
            UIApplication.shared.open(url)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.window?.rootViewController!.present(alert, animated: true)
    }
    
    func askForContactPermission()
    {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        if status == .denied || status == .restricted {
            self.presentAlert()
            return
        }
        
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, error in
            guard granted else {
                DispatchQueue.main.async {
                    self.presentAlert()
                }
                return
            }
            
            // get the contacts
            
            var contacts = [CNContact]()
            let keys = [
                CNContactIdentifierKey as NSString,
                CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                CNContactPhoneNumbersKey,
                CNContactEmailAddressesKey
                ] as [Any]
            let request = CNContactFetchRequest(keysToFetch: keys as! [CNKeyDescriptor])
            
            //let request = CNContactFetchRequest(keysToFetch: )
            do {
                try store.enumerateContacts(with: request) { contact, stop in
                    contacts.append(contact)
                }
            } catch {
                print(error)
            }
            
            // do something with the contacts array (e.g. print the names)
            self.ContactEmailIds.removeAll()
            self.EmailContacts.removeAll()
            let formatter = CNContactFormatter()
            formatter.style = .fullName
            for contact in contacts {
                print(formatter.string(from: contact) ?? "???")
                if(contact.emailAddresses.count > 0)
                {
                    print("contact email address is  : \(String(describing: contact.emailAddresses.first))")
                    let EmailId = (contact.emailAddresses.first?.value as String?)!
                    if(!self.ContactEmailIds.map({ $0.lowercased()}).contains(EmailId.lowercased()))
                    {
                        self.ContactEmailIds.append(EmailId)
                        self.EmailContacts.append(contact)
                    }
                }
            }
        }
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void)
    {
        print("UserNotification Did receive")
        // 1
        let userInfo = response.notification.request.content.userInfo
        
        // 2
        //if let aps = userInfo["aps"] as? [String: AnyObject]{
        
        if(userInfo[PushNotificationKeysConstant.keyType] != nil && userInfo[PushNotificationKeysConstant.keyId] != nil)
        {
            if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeAssign || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeReminder || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskUnCompleted || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskCompleted)
            {
                self.RedirectToProjectTaskList(userInfo as NSDictionary)
            }
//            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskCompleted)
//            {
//                self.RedirectToCompletedTaskList(userInfo as NSDictionary)
//            }
            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeComment)
            {
                self.RedirectToCommentList(userInfo as NSDictionary)
            }
            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemovedBy)
            {
//                if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
//                {
                    self.RedirectToProjectTaskList(userInfo as NSDictionary)
//                }
            }
        }
        print("sent dictionary information is \(userInfo)")
        // }
        completionHandler()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("UserNotification will present")
        
        //self.refreshPages(notification.request.content.userInfo as NSDictionary)
        completionHandler([.sound, .alert, .badge])
    }
    
//    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {
//        print("Did receive remote")
//        self.refreshPages(userInfo as NSDictionary)
//    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping(UIBackgroundFetchResult) -> Void) {
        print("Did receive remote fetch completion")
         NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRefreshNotificationCount), object: nil, userInfo: nil)
       self.refreshPages(userInfo as NSDictionary)
        completionHandler(.noData)
    }
    
    func refreshPages(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UINavigationController) != nil)
        {
            let navVC = self.window?.rootViewController as! UINavigationController
            if(navVC.viewControllers[0].isKind(of: DashBoardVC.self))
            {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                
               if(userInfo[PushNotificationKeysConstant.keyType] != nil)
                //&& userInfo[PushNotificationKeysConstant.keyId] != nil)
               {
                   print("it's dashboard with type not null")
                   if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeAssign)
                   {
                       print("it's TYPE IS ASSIGN")
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectDone), object: nil, userInfo: ["ShowMsg" : 0])
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAssignedTask), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))                        
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeComment || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeEditComment || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDeleteComment)
                   {
                        let id = userInfo[PushNotificationKeysConstant.keyId] as! Int
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyCmtCount:  userInfo[PushNotificationKeysConstant.keyCmtCount] as! Int, "ProjectTaskId" : id])//, "Add1Comment" : "true"
                    
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateCommentList), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeAttachment ||  userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDeleteAttachment)
                    {
                         let id = userInfo[PushNotificationKeysConstant.keyId] as! Int
                         NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyAttachmentCount:  userInfo[PushNotificationKeysConstant.keyAttachmentCount] as! Int, "ProjectTaskId" : id])//, "Add1Comment" : "true"
                     
                         NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateDocumentList), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                    }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
                   {
                        print("it will delete current from list")
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                        
                        if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
                        {
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                        }
                        else if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeTask)
                        {
                            var dict = userInfo as! [AnyHashable : Any]
                            dict["Decrement"] = 1
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
                        }
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemovedTask)
                   {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                    
                        var dict = userInfo as! [AnyHashable : Any]
                        dict["Decrement"] = 1
                        dict[PushNotificationKeysConstant.keyParentId] =  Int((userInfo[PushNotificationKeysConstant.keyParentId] as? String)!)
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemove)
                   {
                        if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
                        {
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                        }
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemovedBy || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeUpdateMember)
                   {
//                        if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
//                        {
                             NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyOtherMembersUpdated), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
//                        }
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeUpdateTask || userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeUpdateProject)
                   {
                        var dict = userInfo as! [AnyHashable : Any]
                        dict[PushNotificationKeysConstant.keyTaskDetails] =  clsTasks_SubProjectsList(fromJson: JSON(userInfo[MainResponseCodeConstant.keyProjectTaskDetails]!))
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDetailsEdited), object: nil, userInfo: dict)
                    
                        if(userInfo[PushNotificationKeysConstant.keyIsParentChanged] as! Int == 1)
                        {                            
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectDone), object: nil, userInfo: ["ShowMsg" : 0])
                            if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeUpdateTask)
                            {
//                                if(userInfo[PushNotificationKeysConstant.keyOldParentId] as! Int != 0)
//                                {
//                                    var dict = userInfo as! [AnyHashable : Any]
//                                    dict[PushNotificationKeysConstant.keyFirstParentProjectId] =  userInfo[PushNotificationKeysConstant.keyOldParentId]  as! Int
//                                    dict[PushNotificationKeysConstant.keyNoOfTasks] =  userInfo[PushNotificationKeysConstant.keyOldParentCount]  as! Int
//                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
//                                }
//                                if(userInfo[PushNotificationKeysConstant.keyNewParentId] as! Int != 0)
//                                {
//                                    var dict = userInfo as! [AnyHashable : Any]
//                                    dict[PushNotificationKeysConstant.keyFirstParentProjectId] =  userInfo[PushNotificationKeysConstant.keyNewParentId]  as! Int
//                                    dict[PushNotificationKeysConstant.keyNoOfTasks] =  userInfo[PushNotificationKeysConstant.keyNewParentCount]  as! Int
//                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
//                                }
                            }
                       }
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskCompleted)
                   {
                        if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeTask)
                        {
                            if(userInfo[PushNotificationKeysConstant.keyIsRepeated] as? Int == 0)
                            {
                                var dict = userInfo as! [AnyHashable : Any]
                                dict["Decrement"] = 1
                                dict[PushNotificationKeysConstant.keyParentId] =  userInfo[PushNotificationKeysConstant.keyId] as? Int
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
                            }
                        
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCompleted), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                        }
                        else if(userInfo[PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
                        {
                                var dict : [AnyHashable : Any] = [:]
                                dict[PushNotificationKeysConstant.keyId] = userInfo[PushNotificationKeysConstant.keyId] as! Int
                                dict[PushNotificationKeysConstant.keyAllParentIds] = userInfo[PushNotificationKeysConstant.keyAllParentIds] as! String
                                           
                                if(userInfo[PushNotificationKeysConstant.keyIsRepeated] as! Int == 1)
                                {
                                       dict[PushNotificationKeysConstant.keyStatus] = 1
                                       var dict2 : [AnyHashable : Any] = [:]
                                       dict2[PushNotificationKeysConstant.keyId] = userInfo[PushNotificationKeysConstant.keyId] as! Int
                                       dict2["OnlyDueDate"] = userInfo[PushNotificationKeysConstant.keyDueDate] as! String
                                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateRepeatingProjectDetails), object: nil, userInfo: dict2)
                                 }
                                 else
                                 {
                                       dict[PushNotificationKeysConstant.keyStatus] = 3
//                                       if(userInfo[PushNotificationKeysConstant.keyLevel] as! String == "1")
//                                       {
                                           dict["RefreshDashBoard"] = 1
//                                       }
                                       if(Int(userInfo[PushNotificationKeysConstant.keyLevel] as! String)! > 1) //else
                                       {
                                           if(userInfo[PushNotificationKeysConstant.keyParentStatus] as! String == "4")
                                           {
                                               var dict2 : [AnyHashable : Any] = [:]
                                               dict2[PushNotificationKeysConstant.keyId] = userInfo[PushNotificationKeysConstant.keyParentId] as! Int
                                               dict2[PushNotificationKeysConstant.keyStatus] = 4
                                              dict2[PushNotificationKeysConstant.keyAllParentIds] = userInfo[PushNotificationKeysConstant.keyAllParentIds] as! String
                                               NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict2)
                                           }
                                       }
                                 }
                                                   
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict)
                        }
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskUnCompleted)
                   {
    
                        var dict = userInfo as! [AnyHashable : Any]
                        dict["Increment"] = 1
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
                    
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskUnCompleted), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                   }
                   else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeReorder)
                   {
                         NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyReorderPerformed), object: nil, userInfo: (userInfo as! [AnyHashable : Any]))
                   }
                
                   NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateNotificationList), object: nil, userInfo: nil)
                }
                
              }
            }
        }
    }
    
    @objc func RedirectToProjectTaskList(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UINavigationController) != nil)
        {
            let navVC = self.window?.rootViewController as! UINavigationController
            if(navVC.viewControllers[0].isKind(of: DashBoardVC.self))
            {
                let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
                if(userInfo[PushNotificationKeysConstant.keyId] as! Int == 0)
                {
                    vc.PrjName = "Inbox"
                    vc.ListFor = "Inbox"
                }
                else
                {
                    vc.PrjName = userInfo[PushNotificationKeysConstant.keyName] as! String
                    vc.PrjId = userInfo[PushNotificationKeysConstant.keyId] as! Int
                    vc.ListFor = "Projects"
                    vc.status = Int(userInfo[PushNotificationKeysConstant.keyProjectStatus] as! String)!
                    if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeTaskCompleted)
                    {
                        vc.NeedToShowCompletedTask = true
                    }
                }
                navVC.pushViewController(vc, animated: false)
            }
            else
            {
                self.perform(#selector(RedirectToProjectTaskList), with: userInfo, afterDelay: 1)
            }
        }
        else
        {
            self.perform(#selector(RedirectToProjectTaskList), with: userInfo, afterDelay: 1)
        }
    }
    
    @objc func RedirectToCommentList(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UINavigationController) != nil)
        {
            let navVC = self.window?.rootViewController as! UINavigationController
            if(navVC.viewControllers[0].isKind(of: DashBoardVC.self))
            {
               let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "CommentListVC") as! CommentListVC
               vc.PrjName = userInfo[PushNotificationKeysConstant.keyName] as! String
               vc.ProjectTaskId = userInfo[PushNotificationKeysConstant.keyId] as! Int
               navVC.pushViewController(vc, animated: false)
            }
            else
            {
                self.perform(#selector(RedirectToCommentList), with: userInfo, afterDelay: 1)
            }
        }
        else
        {
            self.perform(#selector(RedirectToCommentList), with: userInfo, afterDelay: 1)
        }
    }

}

