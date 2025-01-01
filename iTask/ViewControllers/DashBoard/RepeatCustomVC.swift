//
//  RepeatCustomVC.swift
//  iTask
//
//  Created by Intelli on 2019-11-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class RepeatCustomVC: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {

    @IBOutlet weak var vw_header: UIView!
    @IBOutlet weak var vw_clearBG: UIView!
    @IBOutlet weak var tblCustomOptions: UIPickerView!
    @IBOutlet weak var btnFrequency: UIButton!
    @IBOutlet weak var btnEvery: UIButton!
    @IBOutlet weak var vw_pickerContainer: UIView!
    
    var SelectedOption = "Frequency"
    var arFrequencyOptions : [(String, String)] = []
    var arEveryOptions : [String] = []
    var FrequencySelectedIndex = 0
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    var selectedCustomText = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.arFrequencyOptions.append(("Daily","Day"))
        self.arFrequencyOptions.append(("Weekly","Week"))
        self.arFrequencyOptions.append(("Monthly","Month"))
        self.arFrequencyOptions.append(("Yearly","Year"))
      
        self.arEveryOptions.append("1")
        self.arEveryOptions.append("2")
        self.arEveryOptions.append("3")
        self.arEveryOptions.append("4")
        self.arEveryOptions.append("5")
        self.arEveryOptions.append("6")
        
        // Do any additional setup after loading the view.
        
        if(self.selectedCustomText.count > 0)
        {
            self.setSelectedCustomOption()
        }
    }
    
    func setSelectedCustomOption()
    {
        var actText = self.selectedCustomText
        if(self.selectedCustomText.hasPrefix("Every "))
        {
            actText = String(self.selectedCustomText.suffix(self.selectedCustomText.count - 6))
        }
        
        self.btnEvery.setTitle(actText, for: .normal)
        
        let arCnt = actText.split(separator: " ")
        var indx = 1
        if(arCnt.count == 1)
        {
            indx = 0
        }
        
        var MatchString = arCnt[indx]
        if(MatchString.hasSuffix("s"))
        {
              MatchString = MatchString.prefix(MatchString.count - 1)
        }
        
        self.FrequencySelectedIndex = self.arFrequencyOptions.map({ $0.1}).firstIndex(of: String(MatchString))!
        
        
        self.btnFrequency.setTitle(self.arFrequencyOptions[self.FrequencySelectedIndex].0, for: .normal)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
         return (UIDevice.current.userInterfaceIdiom == .pad) ? 44.0 : 30.0
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int
    {
            if(self.SelectedOption == "Frequency")
            {
                return self.arFrequencyOptions.count
            }
            else
            {
                return self.arEveryOptions.count
            }
    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView
    {
         var pickerLabel: UILabel? = (view as? UILabel)
          if pickerLabel == nil {
              pickerLabel = UILabel()
              pickerLabel?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23)! : UIFont(name: "Helvetica", size: 18)!)
              pickerLabel?.textAlignment = .center
          }
        
          pickerLabel?.textColor = UIColor.ColorCodes.themeBlkColor
          if(self.SelectedOption == "Frequency")
          {
               pickerLabel?.text = self.arFrequencyOptions[row].0
          }
          else
          {
               pickerLabel?.text = self.arEveryOptions[row]
          }

          return pickerLabel!
    }
    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
//    {
//        let cellReuseIdentifier = "RepeatCustomTblCell"
//
//        let cell : UITableViewCell = tableView.dequeueReusableCell(withIdentifier: cellReuseIdentifier)!
//        cell.textLabel!.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23)! : UIFont(name: "Helvetica", size: 18)!)
//        cell.textLabel!.textAlignment = .center
//        cell.textLabel!.textColor = UIColor.ColorCodes.themeBlkColor
//
//        return cell
//    }
    
    @IBAction func btnOk_Clicked(_ sender: Any)
    {
        if(self.SelectedOption == "Frequency")
        {
        self.btnFrequency.setTitle(self.arFrequencyOptions[self.tblCustomOptions.selectedRow(inComponent: 0)].0, for: .normal)
            self.FrequencySelectedIndex = self.tblCustomOptions.selectedRow(inComponent: 0)

            let currentText = self.btnEvery.title(for: .normal)
            if(currentText?.split(separator: " ").count == 1)
            {                self.btnEvery.setTitle("\(self.arFrequencyOptions[FrequencySelectedIndex].1)" , for: .normal)

            }
            else
            {
                let everyCount = currentText?.split(separator: " ")[0]
                self.btnEvery.setTitle("\(everyCount!) \(self.arFrequencyOptions[FrequencySelectedIndex].1)s" , for: .normal)
            }
           
        }
        else
        {
            if(self.tblCustomOptions.selectedRow(inComponent: 0) == 0)
            {
                self.btnEvery.setTitle("\(self.arFrequencyOptions[FrequencySelectedIndex].1)" , for: .normal)
            }
            else
            {
                self.btnEvery.setTitle("\(self.arEveryOptions[self.tblCustomOptions.selectedRow(inComponent: 0)]) \(self.arFrequencyOptions[FrequencySelectedIndex].1)s" , for: .normal)
            }
        }
        
        self.vw_header.isUserInteractionEnabled = true
        self.vw_clearBG.isHidden = true
        self.vw_pickerContainer.removeFromSuperview()
        
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDone_Clicked(_ sender: Any)
    {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRepeatCustomSelection), object: nil, userInfo: ["Custom":  self.btnEvery.title(for: .normal)!])
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnFrequency_Clicked(_ sender: Any)
    {
            self.SelectedOption = "Frequency"
            self.AddPickerView()
            let arCnt = self.btnEvery.title(for: .normal)?.split(separator: " ")
            var indx = 1
            if(arCnt?.count == 1)
            {
                indx = 0
            }
            
            var MatchString = arCnt![indx]
            if(MatchString.hasSuffix("s"))
            {
                MatchString = MatchString.prefix(MatchString.count - 1)
            }
        
            self.tblCustomOptions.selectRow(self.arFrequencyOptions.map({ $0.1}).firstIndex(of: String(MatchString))!, inComponent: 0, animated: false)
    }
    
    @IBAction func btnEvery_Clicked(_ sender: Any)
    {
            self.SelectedOption = "Every"
            self.AddPickerView()
            let arCnt = self.btnEvery.title(for: .normal)?.split(separator: " ")
            if(arCnt?.count == 1)
            {
                self.tblCustomOptions.selectRow(0, inComponent: 0, animated: false)
            }
            else
            {
                self.tblCustomOptions.selectRow(self.arEveryOptions.firstIndex(of: String(arCnt![0]))!, inComponent: 0, animated: false)
            }
    }
    
    @IBAction func ClickedOnBgView(_ sender: Any)
    {
            self.vw_header.isUserInteractionEnabled = true
            self.vw_clearBG.isHidden = true
            self.vw_pickerContainer.removeFromSuperview()
    }
    
    func AddPickerView()
    {
          self.vw_header.isUserInteractionEnabled = false
          self.vw_clearBG.isHidden = false
          self.tblCustomOptions.reloadComponent(0)
          let wd = UIScreen.main.bounds.size.width
          let stY = (UIScreen.main.bounds.size.height - self.vw_pickerContainer.frame.size.height)/2
          self.vw_pickerContainer.frame = CGRect(x: (wd - pickerWidth)/2, y: stY, width: pickerWidth, height: self.vw_pickerContainer.frame.size.height)
          self.view.addSubview(self.vw_pickerContainer)
    }

}
