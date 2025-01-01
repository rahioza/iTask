//
//  NotificationOptionsTblCell.swift
//  iTask
//
//  Created by Intelli on 2020-02-04.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class NotificationOptionsTblCell: UITableViewCell {

    @IBOutlet weak var btnPushSelection: UIButton!
    @IBOutlet weak var btnEmailSelection: UIButton!
    @IBOutlet weak var lblOptionTitle: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
