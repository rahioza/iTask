//
//  ReminderVC.swift
//  iTask
//
//  Created by Intelli on 2020-03-11.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class ReminderVC: UIViewController, UITableViewDelegate, UITableViewDataSource
{

    @IBOutlet weak var tblReminderOptions: UITableView!

    var arReminderOptions : [String] = []

    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.tblReminderOptions.register(UINib(nibName: "MainSettingsListTblCell", bundle: nil), forCellReuseIdentifier: "MainSettingsListTblCell")
        
        self.arReminderOptions.append("Remind me via")
        self.arReminderOptions.append("Send automatic reminders")
        
        // Do any additional setup after loading the view.
    }

    @IBAction func btnBack_Clicked(_ sender: Any)
    {
          self.navigationController?.popViewController(animated: false)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arReminderOptions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MainSettingsListTblCell", for: indexPath) as! MainSettingsListTblCell
        cell.selectionStyle = .none
        cell.lblTitle.text = self.arReminderOptions[indexPath.row]
        
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(indexPath.row == 0)
        {
            let RemindViaVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "GeneralSettingVC") as! GeneralSettingVC
            RemindViaVC.calledFrom = "RemindVia"
            self.navigationController?.pushViewController(RemindViaVC, animated: false)
        }
        else if(indexPath.row == 1)
        {
            let ReminderOptionVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "GeneralSettingVC") as! GeneralSettingVC
            ReminderOptionVC.calledFrom = "ReminderOption"
            self.navigationController?.pushViewController(ReminderOptionVC, animated: false)
        }
    }
    
}
