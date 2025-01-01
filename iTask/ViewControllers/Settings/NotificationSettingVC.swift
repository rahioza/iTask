//
//  NotificationSettingVC.swift
//  iTask
//
//  Created by Intelli on 2020-02-04.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class NotificationSettingVC:UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var tblOptions: UITableView!

    let appDel = UIApplication.shared.delegate as! AppDelegate
    //var arOptions : [clsNotificationOption] = []
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!

    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.tblOptions.register(UINib(nibName: "NotificationOptionsTblCell", bundle: nil), forCellReuseIdentifier: "NotificationOptionsTblCell")
        // Do any additional setup after loading the view.
    }

    @IBAction func btnBack_Clicked(_ sender: Any)
    {
          self.navigationController?.popViewController(animated: false)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return appDel.arNotificationSettings.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationOptionsTblCell", for: indexPath) as! NotificationOptionsTblCell
        cell.selectionStyle = .none
        cell.lblOptionTitle.text = appDel.arNotificationSettings[indexPath.row].OptionTitle
        
        cell.btnEmailSelection.isSelected = (appDel.arNotificationSettings[indexPath.row].EmailValue == 1) ? true : false
        cell.btnPushSelection.isSelected = (appDel.arNotificationSettings[indexPath.row].PushValue == 1) ? true : false
        
        cell.btnEmailSelection.tag = indexPath.row
        cell.btnPushSelection.tag = indexPath.row
        
        cell.btnEmailSelection.addTarget(self, action: #selector(btnEmailSelectionClicked(_:)), for: .touchUpInside)
        cell.btnPushSelection.addTarget(self, action: #selector(btnPushSelectionClicked(_:)), for: .touchUpInside)
                                                        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {

    }
    
    @IBAction func btnEmailSelectionClicked(_ sender: Any)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        let btn = sender as! UIButton
        self.CallUpdateUserNotification(keyValue : appDel.arNotificationSettings[btn.tag].KeyValue, notificationOption : NotificationOptions.keyEmail, val : (btn.isSelected) ? 0 : 1, btn : btn)
//            btn.isSelected = val
//            self.appDel.arNotificationSettings[btn.tag].EmailValue = (btn.isSelected) ? 1 : 0
//        })
    }
    
    @IBAction func btnPushSelectionClicked(_ sender: Any)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        let btn = sender as! UIButton
        self.CallUpdateUserNotification(keyValue : appDel.arNotificationSettings[btn.tag].KeyValue, notificationOption : NotificationOptions.keyPush, val : (btn.isSelected) ? 0 : 1, btn : btn)
//            btn.isSelected = val
//            self.appDel.arNotificationSettings[btn.tag].PushValue = (btn.isSelected) ? 1 : 0
//        })
    }
    
    func CallUpdateUserNotification(keyValue : String, notificationOption : String, val : Int, btn : UIButton)
    {
        
        let params : [String : Any] = [NotificationSettingsParam.keyKeyValue : keyValue , NotificationSettingsParam.keyNotificationOption : notificationOption, NotificationSettingsParam.keyOptionValue : val]
          NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_notification_settings_api, parameters: params) { (response) in
          
              self.view.isUserInteractionEnabled = true
              self.act_indicator.stopAnimating()
            
              if (response.error == nil)
              {
                  if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                  {
                        //returnVal((val == 0) ? false : true)
                        DispatchQueue.main.async
                        {
                            btn.isSelected = (val == 0) ? false : true
                            if(notificationOption == NotificationOptions.keyEmail)
                            {
                                self.appDel.arNotificationSettings[btn.tag].EmailValue = val
                            }
                            else
                            {
                                self.appDel.arNotificationSettings[btn.tag].PushValue = val
                            }
                        }
                        
                  }
                  else
                  {
                      self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                     // returnVal((val == 0) ? true : false)
                  }
              }
              else
              {
                   self.showMessageAlert(message: response.error!.localizedDescription)
                  // returnVal((val == 0) ? true : false)
              }
          }
    }
    
}
