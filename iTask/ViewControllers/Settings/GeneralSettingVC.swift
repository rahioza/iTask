//
//  GeneralSettingVC.swift
//  iTask
//
//  Created by Intelli on 2020-02-04.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class GeneralSettingVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {

    @IBOutlet weak var tblOptions: UITableView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var cns_scrbarHeight: NSLayoutConstraint!
    @IBOutlet var scrBar: UISearchBar!

    var arOptions : [String] = []
    var calledFrom = ""
    var currentZone = "UTC"
    var arSearchedOptions : [String] = []
    var isInSearchMode = false

    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.tblOptions.register(UINib(nibName: "SettingsListTblCell", bundle: nil), forCellReuseIdentifier: "SettingsListTblCell")
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
                
        if(self.calledFrom == "TimeZone")
        {
            self.lblTitle.text = "TIMEZONE"
            self.scrBar.isHidden = false
            self.cns_scrbarHeight.constant = 56
            if(CommonUtility.shared.getUserTimeZone() == ""){}else{ self.currentZone = CommonUtility.shared.getUserTimeZone() }
        }
        else if(self.calledFrom == "RemindVia")
        {
            self.lblTitle.text = "REMIND ME VIA"
            self.arOptions.append("Mobile Push Notification")
            self.arOptions.append("Desktop Push Notification")
            self.arOptions.append("Email")
        }
        else if(self.calledFrom == "ReminderOption")
        {
             self.lblTitle.text = "SEND AUTOMATIC REMINDERS"
             self.arOptions.append("None")
             self.arOptions.append("At time of event")
             self.arOptions.append("5 minutes before")
             self.arOptions.append("10 minutes before")
             self.arOptions.append("15 minutes before")
             self.arOptions.append("30 minutes before")
             self.arOptions.append("1 hour before")
             self.arOptions.append("2 hours before")
             self.arOptions.append("3 hours before")
             self.arOptions.append("1 day before")
             self.arOptions.append("2 days before")
             self.arOptions.append("3 days before")
             self.arOptions.append("1 week before")
        }
        else
        {
            self.arOptions.append("Timezone")
            self.arOptions.append("Reminders")
            self.arOptions.append("Notification")
            self.tblOptions.register(UINib(nibName: "MainSettingsListTblCell", bundle: nil), forCellReuseIdentifier: "MainSettingsListTblCell")
        }
        
        // Do any additional setup after loading the view.
    }

    @IBAction func btnBack_Clicked(_ sender: Any)
    {
          self.navigationController?.popViewController(animated: false)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.calledFrom == "TimeZone") ? ( (self.isInSearchMode) ? self.arSearchedOptions.count : AppDelegate.sharedDelegate().arAllTimeZonesList.count) : self.arOptions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if(self.calledFrom == "")
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "MainSettingsListTblCell", for: indexPath) as! MainSettingsListTblCell
            cell.selectionStyle = .none
            cell.lblTitle.text = self.arOptions[indexPath.row]
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsListTblCell", for: indexPath) as! SettingsListTblCell
        cell.selectionStyle = .none
        if(self.calledFrom == "TimeZone")
        {
            if(self.isInSearchMode)
            {
                cell.lblTitle.text = arSearchedOptions[indexPath.row]
            }
            else
            {
                cell.lblTitle.text = AppDelegate.sharedDelegate().arAllTimeZonesList[indexPath.row]
            }
            cell.imgSelectedIcon.isHidden = (cell.lblTitle.text == self.currentZone) ? false : true
        }
        else
        {
            cell.lblTitle.text = self.arOptions[indexPath.row]
            if(self.calledFrom == "ReminderOption")
            {
                cell.imgSelectedIcon.isHidden = (cell.lblTitle.text == AppDelegate.sharedDelegate().DefaultReminderOption) ? false : true
            }
            else if(self.calledFrom == "RemindVia")
            {
                cell.imgSelectedIcon.isHidden = false
                if(indexPath.row == 0)
                {
                    cell.imgSelectedIcon.image = (AppDelegate.sharedDelegate().RemindViaMobilePush == 1) ? UIImage(named: "icon_add_contact_selected") : UIImage(named: "icon_add_contact_unselected")
                    
                }
                else if(indexPath.row == 1)
                {
                    cell.imgSelectedIcon.image = (AppDelegate.sharedDelegate().RemindViaDesktopPush == 1) ? UIImage(named: "icon_add_contact_selected") : UIImage(named: "icon_add_contact_unselected")
                    
                }
                else
                {
                    cell.imgSelectedIcon.image = (AppDelegate.sharedDelegate().RemindViaEmail == 1) ? UIImage(named: "icon_add_contact_selected") : UIImage(named: "icon_add_contact_unselected")
                }
            }
        }
                
        return cell
    }
        
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(self.calledFrom == "TimeZone")
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            let selectedTimeZone =  ((self.isInSearchMode) ? self.arSearchedOptions[indexPath.row] : AppDelegate.sharedDelegate().arAllTimeZonesList[indexPath.row])
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_timezone_api, parameters: [ UpdateTimeZoneParam.keyTimeZone : selectedTimeZone]) { (response) in
            
                self.view.isUserInteractionEnabled = true
                self.act_indicator.stopAnimating()
              
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        self.currentZone = selectedTimeZone
                        CommonUtility.shared.setUserTimeZone(str: self.currentZone)
                        self.tblOptions.reloadData()
                        AppDelegate.sharedDelegate().window?.makeToast("Timezone Updated Successfully.")
                        //self.navigationController?.popViewController(animated: false)
                    }
                    else
                    {
                        self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                     self.showMessageAlert(message: response.error!.localizedDescription)
                }
            }
            return
        }
        else if(self.calledFrom == "ReminderOption")
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_default_reminder_api, parameters: [ UpdateReminderOptionKey.keyReminderOption : self.arOptions[indexPath.row] ]) { (response) in
            
                self.view.isUserInteractionEnabled = true
                self.act_indicator.stopAnimating()
              
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        AppDelegate.sharedDelegate().DefaultReminderOption = self.arOptions[indexPath.row]
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDefaultReminderSet), object: nil, userInfo: nil)
                        self.tblOptions.reloadData()
                        self.view.makeToast("Reminder Settings Updated Successfully.")
                        //self.navigationController?.popViewController(animated: false)
                    }
                    else
                    {
                        self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                     self.showMessageAlert(message: response.error!.localizedDescription)
                }
            }
            return
        }
        else if(self.calledFrom == "RemindVia")
        {
            if(indexPath.row == 0)
            {
                //email/mobile_notification/desktop_notification
                self.CallUpdateRemindViaSettings(Type: "mobile_notification", Option: (AppDelegate.sharedDelegate().RemindViaMobilePush == 1) ? 0 : 1)
            }
            else if(indexPath.row == 1)
            {
                self.CallUpdateRemindViaSettings(Type: "desktop_notification", Option: (AppDelegate.sharedDelegate().RemindViaDesktopPush == 1) ? 0 : 1)
            }
            else
            {
                self.CallUpdateRemindViaSettings(Type: "email", Option: (AppDelegate.sharedDelegate().RemindViaEmail == 1) ? 0 : 1)
            }
            return
        }
        
        
        if(indexPath.row == 0)
        {
            let timeZoneVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "GeneralSettingVC") as! GeneralSettingVC
            timeZoneVC.calledFrom = "TimeZone"
            self.navigationController?.pushViewController(timeZoneVC, animated: false)
        }
        else if(indexPath.row == 1)
        {
            let reminderVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "ReminderVC")
            self.navigationController?.pushViewController(reminderVC, animated: false)
        }
        else if(indexPath.row == 2)
        {
            let notificationVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "NotificationSettingVC")
            self.navigationController?.pushViewController(notificationVC, animated: false)
        }
    }
    
    func CallUpdateRemindViaSettings(Type : String, Option : Int)
    {
        
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        let params : [String : Any] = [UpdateRemindViaKey.keyType : Type , UpdateRemindViaKey.keyValue : Option]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_remind_via_api, parameters: params) { (response) in
          
              self.view.isUserInteractionEnabled = true
              self.act_indicator.stopAnimating()
            
              if (response.error == nil)
              {
                  if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                  {
                        //DispatchQueue.main.async
                        //{
                            if(Type == "email")
                            {
                                AppDelegate.sharedDelegate().RemindViaEmail = Option
                            }
                            else if(Type == "mobile_notification")
                            {
                                AppDelegate.sharedDelegate().RemindViaMobilePush = Option
                            }
                            else if(Type == "desktop_notification")
                            {
                                AppDelegate.sharedDelegate().RemindViaDesktopPush = Option
                            }
                             self.tblOptions.reloadData()
                             self.view.makeToast("Reminder Settings Updated Successfully.")
                       // }
                        
                  }
                  else
                  {
                      self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                  }
              }
              else
              {
                   self.showMessageAlert(message: response.error!.localizedDescription)
              }
          }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
             self.scrBar.resignFirstResponder()
     }
         
     func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        self.removeSearchMode()
        self.tblOptions.reloadData()
     }
    
     func removeSearchMode()
     {
        self.isInSearchMode = false
        self.scrBar.resignFirstResponder()
        self.scrBar.text = ""
     }
    
     func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String)
     {
            if(searchText.count > 0)
            {
                self.arSearchedOptions = AppDelegate.sharedDelegate().arAllTimeZonesList.filter({ $0.lowercased().contains(searchText.lowercased()) })
                self.isInSearchMode = true
                self.tblOptions.reloadData()
            }
            else
            {
                self.arSearchedOptions = AppDelegate.sharedDelegate().arAllTimeZonesList
                self.tblOptions.reloadData()
            }
     }
}
