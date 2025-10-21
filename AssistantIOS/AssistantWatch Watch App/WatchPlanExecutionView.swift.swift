//import SwiftUI
//
//struct WatchPlanExecutionView: View {
//    @EnvironmentObject var connectivityManager: WatchConnectivityManager
//    
//    var body: some View {
//        NavigationView {
//            Group {
//                if connectivityManager.planSubtasks.isEmpty {
//                    VStack {
//                        Text("No productivity plan available.")
//                            .font(.caption)
//                            .foregroundColor(.secondary)
//                            .padding()
//                        Text("Please generate a plan from your iOS device.")
//                            .font(.caption2)
//                    }
//                } else {
//                    List {
//                        ForEach(Array(connectivityManager.planSubtasks.enumerated()), id: \.element.id) { index, task in
//                            NavigationLink(destination: WatchTaskDetailView(subtasks: $connectivityManager.planSubtasks, taskIndex: index)) {
//                                VStack(alignment: .leading) {
//                                    Text(task.title)
//                                        .font(.headline)
//                                    Text("Duration: \(Int(task.duration / 60)) minutes")
//                                        .font(.caption)
//                                    if task.isBreak {
//                                        Text("Break")
//                                            .foregroundColor(.blue)
//                                    }
//                                }
//                                .padding(4)
//                            }
//                        }
//                    }
//                    .listStyle(CarouselListStyle())
//                }
//            }
//            .navigationTitle("Plan")
//        }
//    }
//}
//
//struct WatchPlanExecutionView_Previews: PreviewProvider {
//    static var previews: some View {
//        WatchPlanExecutionView().environmentObject(WatchConnectivityManager())
//    }
//}
import SwiftUI

struct WatchPlanExecutionView: View {
    @EnvironmentObject var connectivityManager: WatchConnectivityManager

    var body: some View {
        NavigationView {
            Group {
                if connectivityManager.planSubtasks.isEmpty {
                    VStack {
                        Text("All tasks completed!")
                            .font(.caption)
                            .padding()
                        NavigationLink(destination: AnalyticsView()) {
                            Text("Show Analytics")
                                .padding()
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                } else {
                    List {
                        ForEach(Array(connectivityManager.planSubtasks.enumerated()), id: \.element.id) { index, task in
                            NavigationLink(destination: WatchTaskDetailView(subtasks: $connectivityManager.planSubtasks, taskIndex: index)) {
                                VStack(alignment: .leading) {
                                    Text(task.title)
                                        .font(.headline)
                                    Text("Duration: \(Int(task.duration / 60)) minutes")
                                        .font(.caption)
                                    if task.isBreak {
                                        Text("Break")
                                            .foregroundColor(.blue)
                                    }
                                }
                                .padding(4)
                            }
                        }
                    }
                    .listStyle(CarouselListStyle())
                }
            }
            .navigationTitle("Plan")
        }
    }
}

struct WatchPlanExecutionView_Previews: PreviewProvider {
    static var previews: some View {
        WatchPlanExecutionView().environmentObject(WatchConnectivityManager())
    }
}
