//
//  MindbookWidgetBundle.swift
//  MindbookWidget
//
//  Created by 블슈 on 11/29/26.
//

import WidgetKit
import SwiftUI

@main
struct MindbookWidgetBundle: WidgetBundle {
    var body: some Widget {
        MindbookWidget()
        MindbookWidgetControl()
        MindbookWidgetLiveActivity()
    }
}
