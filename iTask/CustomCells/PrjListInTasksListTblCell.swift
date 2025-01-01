//
//  TasksListTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-11-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class PrjListiTasksListTblCell: UITableViewCell {

    @IBOutlet weak var lblTaskTitle: UILabel!
    @IBOutlet weak var btnSelection: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
