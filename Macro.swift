import Foundation

// Same JSON that Press Planner exports ("JSON" format).
struct Btn: Codable, Identifiable { var id: String; var name: String; var x: Double; var y: Double; var c: String? }
struct Ev: Codable, Identifiable { var id: String; var b: String; var s: Double; var e: Double }
struct Plan: Codable {
    var buttons: [Btn]; var events: [Ev]; var dur: Double?
    static let measured: Plan = {
        let run: [(Double, Double, String)] = [(0.03,0.77,"gas"),(6.37,7.93,"gas"),(8.07,8.17,"brake"),(10.13,11.07,"gas"),(14.97,18.30,"gas"),(21.50,21.60,"brake"),(24.13,24.73,"gas"),(26.77,30.07,"gas"),(30.13,30.63,"brake"),(32.53,32.63,"brake"),(33.10,35.77,"gas"),(35.87,36.03,"brake")]
        return Plan(buttons: [Btn(id:"gas",name:"GAS",x:0.911,y:0.798,c:nil), Btn(id:"brake",name:"BRAKE",x:0.175,y:0.846,c:nil)],
                    events: run.enumerated().map { Ev(id:"e\($0.offset)", b:$0.element.2, s:$0.element.0, e:$0.element.1) }, dur: 38)
    }()
}
