//
//  ToasterVisiblity.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-18.
//
import SwiftUI

@Observable
class Toaster {
    var isSidebarVisible: Bool = false
    var isToasterVisible: Bool = false
    var message: String = ""
    var header: String = ""
    var type: ToastType = .info

    func createToaster(head: String, msg: String, toasttype: ToastType) {
        isToasterVisible = true
        message = msg
        header = head
        type = type
    }
}
