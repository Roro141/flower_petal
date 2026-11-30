import Foundation
import SwiftUI
import Testing
import CryptoKit
@testable import flower

/// Checks for the milestone 1 pieces: petal geometry, stored rows, seeded
/// randomness and the widget's PNG renderer.
struct WindowsillTests {

    @Test func petalPathIsMirroredAcrossTheFold() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 100)
        for shape in Petal.sampleShapes {
            let bounds = PetalPath(points: shape).path(in: rect).boundingRect
            #expect(!bounds.isEmpty)
            // Mirrored halves: as far left of the fold as right of it (give or
            // take the hand-cut wobble, which is at most 0.75 pt).
            #expect(abs(bounds.midX - rect.midX) < 2)
        }
    }

    @Test func roughEdgeStaysCloseToTheLineAndRepeats() {
        let square = [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0), CGPoint(x: 100, y: 100), CGPoint(x: 0, y: 100)]
        var first = SeededRandom(seed: 4)
        var second = SeededRandom(seed: 4)
        let path = RoughEdge.path(through: square, random: &first)
        #expect(path == RoughEdge.path(through: square, random: &second))
        // Never more than 0.75 pt off the square's edges.
        #expect(CGRect(x: -0.75, y: -0.75, width: 101.5, height: 101.5).contains(path.boundingRect))
        #expect(path.boundingRect.contains(CGRect(x: 0.75, y: 0.75, width: 98.5, height: 98.5)))
    }

    @Test func petalPathIgnoresTooFewPoints() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 100)
        #expect(PetalPath(points: [[0, 0], [0.2, 0.5]]).path(in: rect).isEmpty)
        #expect(PetalPath(points: [[0, 0], [0.2], [0.3, 0.6]]).path(in: rect).isEmpty)
    }

    @Test(arguments: [
        ("dots", Paper.dots), ("gingham", .gingham), ("newsprint", .newsprint),
        ("#C8473B", .dots), ("#9C88B8", .stripe), ("#E2B53E", .ditsy), ("nonsense", .dots),
    ])
    func storedPatternsMapToPapers(stored: String, paper: Paper) {
        #expect(Paper(stored: stored) == paper)
    }

    @Test func rowWithPointsKeepsThem() throws {
        let json = #"[{"id":31,"profile_id":"b","pattern":"gingham","n_petals":5,"points":[[0,0],[0.2,0.12],[0.36,0.34],[0,0.78]],"created_at":"2026-11-14T22:46:11.61449+00:00"}]"#
        let row = try decodeRows(json)[0]
        let petal = Petal(row: row)
        #expect(petal.id == 31)
        #expect(petal.owner == "b")
        #expect(petal.pattern == .gingham)
        #expect(petal.nPetals == 5)
        #expect(petal.points.count == 4)
        #expect(petal.createdAt != nil)
    }

    @Test func spikeRowWithoutPointsGetsASampleShape() throws {
        let json = ##"[{"id":20,"profile_id":"b","pattern":"#E2B53E","n_petals":8,"points":null}]"##
        let petal = Petal(row: try decodeRows(json)[0])
        #expect(petal.pattern == .ditsy)
        #expect(Petal.sampleShapes.contains(petal.points))
    }

    @Test func newPetalLeavesOwnerIdAndTimeToTheServer() throws {
        let row = PetalService.NewPetal(group_id: "g", points: [[0, 0], [0.3, 0.5], [0, 1]], pattern: "dots", n_petals: 6)
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(row)) as? [String: Any]
        #expect(object?["id"] == nil)
        #expect(object?["profile_id"] == nil)
        #expect(object?["created_at"] == nil)
        #expect(object?["group_id"] as? String == "g")
        #expect(object?["pattern"] as? String == "dots")
    }

    @Test func pickedCentreIsSavedAndReadBack() throws {
        let row = PetalService.NewPetal(group_id: "g", points: [[0, 0], [0.3, 0.5], [0, 1]], pattern: "dots",
                                        n_petals: 6, centre: FlowerCentre.crossStitch.rawValue)
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(row)) as? [String: Any]
        #expect(object?["centre"] as? String == "cross")

        let json = #"[{"id":3,"profile_id":"b","pattern":"dots","n_petals":6,"points":[[0,0],[0.3,0.5],[0,1]],"centre":"star"}]"#
        #expect(Petal(row: try decodeRows(json)[0]).centre == .star)
        // Rows from before centres were saved keep the owner's usual one.
        let old = #"[{"id":4,"profile_id":"b","pattern":"dots","n_petals":6,"points":[[0,0],[0.3,0.5],[0,1]]}]"#
        #expect(Petal(row: try decodeRows(old)[0]).centre == nil)
    }

    @Test func fetchingEveryColumnStillReadsTheRow() throws {
        // select=* also brings group_id and anything added later; those are skipped.
        let json = #"[{"id":5,"profile_id":"b","group_id":"g","pattern":"stripe","n_petals":7,"points":[[0,0],[0.3,0.5],[0,1]],"created_at":"2026-11-14T22:46:11.61449+00:00","someday":true}]"#
        let petal = Petal(row: try decodeRows(json)[0])
        #expect(petal.pattern == .stripe && petal.nPetals == 7 && petal.centre == nil)
    }

    @Test func lightFollowsTheClock() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        func at(_ hour: Int, _ minute: Int = 0) throws -> Date {
            try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 27, hour: hour, minute: minute)))
        }
        #expect(Light.at(try at(5, 59), calendar: calendar) == .night)
        #expect(Light.at(try at(6), calendar: calendar) == .day)
        #expect(Light.at(try at(16, 59), calendar: calendar) == .day)
        #expect(Light.at(try at(17), calendar: calendar) == .sunset)
        #expect(Light.at(try at(19), calendar: calendar) == .night)
        // From 4 pm: sunset at 5, night at 7, day at 6 tomorrow, all within a day.
        let changes = Light.changes(after: try at(16), calendar: calendar)
        #expect(changes.map { calendar.component(.hour, from: $0) } == [17, 19, 6])
    }

    @Test func roomsSetEveryPartOfTheWindow() {
        #expect(Room.all.count == 6)
        let cityFlat = Room.all[0].style
        #expect(cityFlat.covering == .blinds && cityFlat.view == .rooftops && cityFlat.wall == .blush)
        #expect(FabricColour.gingham.pattern == .gingham && FabricColour.cream.pattern == nil)
    }

    @Test func everyNewPaperHasADrawing() {
        let newPapers = Paper.allCases.filter { !Paper.originals.contains($0) }
        #expect(newPapers.count == 40)
        for paper in newPapers {
            #expect(PaperArt.hasDrawing(for: paper), "\(paper.name) has no drawing")
        }
        // The originals stay first, so stand-ins and older flowers don't change.
        #expect(Array(Paper.allCases.prefix(5)) == Paper.originals)
    }

    @Test func centresKeepTheirOrderSoEveryonesUsualCentreStays() {
        #expect(FlowerCentre.allCases == [.button, .seeds, .crossStitch, .star, .kraft])
        #expect(Set(FlowerCentre.pickerOrder) == Set(FlowerCentre.allCases))
    }

    @Test func fullnessScalesTheWidthOnlyAndStaysInTheSquare() {
        let points: [[Double]] = [[0, 0], [0.3, 0.4], [0.9, 0.6], [0, 1]]
        let full = CutShape.widened(points, by: 1.2)
        #expect(full.map { $0[1] } == points.map { $0[1] })
        #expect(abs(full[1][0] - 0.36) < 0.001)
        #expect(full[2][0] == 1)
        #expect(CutShape.widened(points, by: 0.8)[1][0] < 0.3)
        #expect(CutShape.widened(points, by: 1) == points)
    }

    @Test func liveFlowerAppearsWhileStillCutting() throws {
        // Out from the crease and up, not back yet.
        let open = [CGPoint(x: 0, y: 300), CGPoint(x: 60, y: 250), CGPoint(x: 80, y: 180), CGPoint(x: 40, y: 120)]
        let points = try #require(CutShape.previewPoints(from: open))
        #expect(points.first == [0, 0])
        #expect(points.last?.first == 0)
        // Just a touch on the crease isn't a flower yet.
        #expect(CutShape.previewPoints(from: [CGPoint(x: 0, y: 300)]) == nil)
        #expect(CutShape.previewPoints(from: [CGPoint(x: 0, y: 300), CGPoint(x: 0, y: 250)]) == nil)
    }

    @Test func sillPutsMeFirstThenFriendsInJoinOrder() {
        let start = Date(timeIntervalSince1970: 0)
        let members = [
            Member(id: "c", name: "cleo", joinedAt: start.addingTimeInterval(30)),
            Member(id: "me", name: "roha", joinedAt: start.addingTimeInterval(20)),
            Member(id: "a", name: "ada", joinedAt: start),
        ]
        #expect(Sill.sillOrder(members, me: "me").map(\.id) == ["me", "a", "c"])
    }

    @Test func placeholdersAndPotsGoByJoinOrderSoEveryPhoneAgrees() {
        let start = Date(timeIntervalSince1970: 0)
        let members = (0..<4).map { Member(id: "m\($0)", name: "m\($0)", joinedAt: start.addingTimeInterval(Double($0))) }
        // Two phones: each puts its own person first.
        let onPhone1 = Sill(groupID: "", inviteCode: "", myID: "m2", members: Sill.sillOrder(members, me: "m2"), petals: [])
        let onPhone2 = Sill(groupID: "", inviteCode: "", myID: "m0", members: Sill.sillOrder(members, me: "m0"), petals: [])
        let petals1 = Sill.petals(for: onPhone1.members, latest: [])
        let petals2 = Sill.petals(for: onPhone2.members, latest: [])
        for member in members {
            let a = petals1.first { $0.owner == member.id }
            let b = petals2.first { $0.owner == member.id }
            #expect(a?.pattern == b?.pattern && a?.points == b?.points)
            #expect(onPhone1.joinRank(of: member.id) == onPhone2.joinRank(of: member.id))
        }
        // Different people get different placeholders (up to five).
        #expect(Set(petals1.map(\.pattern)).count == 4)
    }

    // MARK: - Wind

    private func gustySill(seeds: [Int], firstGustAt: Date = Date(timeIntervalSince1970: 1_000)) -> Sill {
        let start = Date(timeIntervalSince1970: 0)
        let members = (0..<4).map { Member(id: "m\($0)", name: "m\($0)", joinedAt: start.addingTimeInterval(Double($0))) }
        var sill = Sill(groupID: "g", inviteCode: "", myID: "m0", members: members,
                        petals: Sill.petals(for: members, latest: []))
        // Falling petals are off in the app for now; these tests check how they'd fall.
        sill.petalsFall = true
        sill.gusts = seeds.enumerated().map { index, seed in
            Gust(id: index + 1, seed: seed, createdAt: firstGustAt.addingTimeInterval(Double(index) * 60))
        }
        return sill
    }

    @Test func petalsStayOnWhileFallingIsOff() {
        var sill = gustySill(seeds: [12, 34, 56])
        sill.petalsFall = Sill.petalsFallInGusts
        #expect(sill.windLosses.isEmpty)
        for petal in sill.petals {
            #expect(sill.missingPetals(for: petal).isEmpty)
        }
    }

    @Test func aGustAimsAtOneOrTwoDifferentFlowers() {
        for seed in 0..<50 {
            let sill = gustySill(seeds: [seed])
            let aims = sill.aims(of: sill.gusts[0])
            #expect((1...2).contains(aims.count))
            #expect(Set(aims.map(\.owner)).count == aims.count)
        }
    }

    @Test func everyPhoneSeesTheSameLosses() {
        let sill = gustySill(seeds: [12, 34, 56])
        var otherPhone = sill
        otherPhone.myID = "m3"
        otherPhone.members = Sill.sillOrder(sill.members, me: "m3")
        otherPhone.petals = Sill.petals(for: otherPhone.members, latest: [])
        for petal in sill.petals {
            let same = otherPhone.petals.first { $0.owner == petal.owner }!
            #expect(sill.missingPetals(for: petal) == otherPhone.missingPetals(for: same))
        }
    }

    @Test func gustsAddUpAndNeverTakeTheSamePetalTwice() {
        // Many gusts: every loss is a different petal, and fallen petals match the gaps.
        let sill = gustySill(seeds: Array(1...30))
        for petal in sill.petals {
            let losses = sill.windLosses[petal.owner] ?? []
            #expect(Set(losses.map(\.petal)).count == losses.count)
            #expect(sill.missingPetals(for: petal).count == losses.count)
            // Always still a flower.
            #expect(min(max(petal.nPetals, 5), 8) - losses.count >= 2)
        }
        let total = sill.windLosses.values.map(\.count).reduce(0, +)
        #expect(total > sill.gusts.count / 2)
    }

    @Test func aFlowerPlantedAfterTheGustsIsWholeAndItsFallenPetalsAreSwept() throws {
        var sill = gustySill(seeds: [99, 98, 97])
        let owner = try #require(sill.windLosses.keys.first)
        let index = try #require(sill.petals.firstIndex { $0.owner == owner })
        #expect(!sill.missingPetals(for: sill.petals[index]).isEmpty)

        let afterAll = sill.gusts.last!.createdAt.addingTimeInterval(60)
        sill.petals[index] = Petal(id: 7, owner: owner, pattern: .dots, nPetals: 6,
                                   points: Petal.sampleShapes[0], createdAt: afterAll)
        #expect(sill.missingPetals(for: sill.petals[index]).isEmpty)
        #expect(sill.windLosses[owner] == nil)
    }

    @Test func whileTheNewestGustBlowsOnlyItsPetalsAreStillOn() {
        let sill = gustySill(seeds: Array(1...10))
        for petal in sill.petals {
            let all = sill.missingPetals(for: petal)
            let before = sill.missingPetals(for: petal, exceptNewest: true)
            #expect(before.isSubset(of: all))
            let newest = (sill.windLosses[petal.owner] ?? []).filter { $0.gust == sill.gust }.count
            #expect(all.count - before.count == newest)
        }
    }

    @Test func leansStayBetweenTenAndTwentyTwoDegrees() {
        let gust = Gust(id: 3, seed: 5, createdAt: .now)
        for owner in ["a", "b", "c", "d", "e", "f"] {
            #expect((10...22).contains(gust.lean(for: owner)))
        }
    }

    @Test func membersWithoutAPetalGetUniquePlaceholders() {
        let members = (0..<6).map { Member(id: "m\($0)", name: "m\($0)") }
        // Saved petals always have positive ids from the server.
        let planted = Petal(id: 42, owner: "m2", pattern: .dots, nPetals: 6, points: Petal.sampleShapes[0],
                            createdAt: .now)
        let petals = Sill.petals(for: members, latest: [planted])
        #expect(petals.map(\.owner) == members.map(\.id))
        #expect(Set(petals.map(\.id)).count == 6)
        #expect(petals.filter { $0.owner != "m2" }.allSatisfy { $0.createdAt == nil })
    }

    @Test func seededRandomRepeatsPerOwnerAndDiffersBetweenOwners() {
        var first = SeededRandom("junie")
        var again = SeededRandom("junie")
        var other = SeededRandom("roha")
        let a = (0..<5).map { _ in first.next() }
        #expect(a == (0..<5).map { _ in again.next() })
        #expect(a != (0..<5).map { _ in other.next() })
        #expect(a.allSatisfy { (0..<1).contains($0) })
    }

    @Test func samplesShowAllFiveCentresAndPots() {
        let centres = Set(Petal.samples.map { FlowerCentre.for(owner: $0.owner) })
        #expect(centres.count == FlowerCentre.allCases.count)
        let pots = Set((0..<5).map { PotStyle.forSill($0) })
        #expect(pots.count == PotStyle.allCases.count)
    }

    @Test func flowerWiltsOnlyAfterItsTime() {
        let planted = Date(timeIntervalSince1970: 1_000_000)
        var petal = Petal.samples[0]
        petal.createdAt = planted
        #expect(!petal.isWilted(at: planted))
        #expect(!petal.isWilted(at: planted.addingTimeInterval(Petal.wiltsAfter - 1)))
        #expect(petal.isWilted(at: planted.addingTimeInterval(Petal.wiltsAfter)))
        // A petal that hasn't been saved yet has no date, so it never wilts.
        #expect(!Petal.samples[0].isWilted(at: .distantFuture))
    }

    @Test func signInFindsTheNonceAppleActuallyUsed() throws {
        let nonces = Nonces()
        let first = nonces.issue()
        _ = nonces.issue()   // the button asked again; Apple used the first one
        // A fake identity token whose nonce claim is the first hash.
        let claims = try JSONSerialization.data(withJSONObject: ["nonce": first, "sub": "x"])
        let payload = claims.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        let token = "header.\(payload).signature"
        let raw = try #require(nonces.raw(for: token))
        #expect(SHA256.hash(data: Data(raw.utf8)).map { String(format: "%02x", $0) }.joined() == first)
        #expect(nonces.raw(for: "not-a-token") == nil)
    }

    @Test func randomPetalIsAValidSample() {
        let petal = Petal.random(owner: "a")
        #expect((5...8).contains(petal.nPetals))
        #expect(Petal.sampleShapes.contains(petal.points))
    }

    @MainActor
    @Test func rendererWritesAndReloadsPlantImages() throws {
        try #require(FlowerStore.containerURL != nil, "App Group container is missing")
        let sill = Sill.preview
        FlowerRenderer.render(sill, onlyMissing: false)
        for petal in sill.petals {
            for wilted in [false, true] {
                let image = try #require(FlowerRenderer.image(for: petal, in: sill, wilted: wilted))
                #expect(image.width == Int(FlowerRenderer.plantSize * FlowerRenderer.scale))
            }
        }
    }

    // MARK: - Cutting

    private let sheet = CGSize(width: 260, height: 360)

    @Test func cutStaysOnTheSheet() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 500, y: -80))
        cut.touchMoved(to: CGPoint(x: 120, y: 900))
        for point in cut.strokes.joined() {
            #expect((0...sheet.width).contains(point.x))
            #expect((0...sheet.height).contains(point.y))
        }

        var below = CutDrawing(size: sheet)
        below.touchDown(at: CGPoint(x: 5, y: 420))   // on the crease line but past the paper
        #expect(below.strokes.isEmpty)
    }

    @Test func cutStartSnapsToCreaseAndIgnoresFarTouches() {
        var far = CutDrawing(size: sheet)
        far.touchDown(at: CGPoint(x: 100, y: 200))
        #expect(far.strokes.isEmpty)

        var near = CutDrawing(size: sheet)
        near.touchDown(at: CGPoint(x: 18, y: 200))
        #expect(near.strokes.first?.first == CGPoint(x: 0, y: 200))
    }

    @Test func liftPausesAndNearbyTouchResumes() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 5, y: 300))
        cut.touchMoved(to: CGPoint(x: 60, y: 250))
        cut.touchUp(at: CGPoint(x: 60, y: 250))
        #expect(!cut.isClosed)

        cut.touchDown(at: CGPoint(x: 200, y: 50))   // far from the end: ignored
        #expect(cut.strokes.count == 1)
        cut.touchDown(at: CGPoint(x: 70, y: 245))   // near the end: resumes
        #expect(cut.strokes.count == 2)
        #expect(cut.strokes[1].first == CGPoint(x: 60, y: 250))
    }

    @Test func fingerOnTheEndOfAPausedCutResumesIt() {
        var cut = CutDrawing(size: sheet)
        let reach: CGFloat = 44
        // A fresh touch puts the knife straight above the finger.
        #expect(cut.knifeOffset(forFingerAt: CGPoint(x: 10, y: 300), reach: reach) == CGSize(width: 0, height: -reach))

        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 80, y: 220))
        cut.touchUp(at: CGPoint(x: 80, y: 220))

        // Finger lands right on the end of the line: the knife moves onto the end.
        let finger = CGPoint(x: 84, y: 226)
        let offset = cut.knifeOffset(forFingerAt: finger, reach: reach)
        let knife = CGPoint(x: finger.x + offset.width, y: finger.y + offset.height)
        #expect(knife == CGPoint(x: 80, y: 220))
        cut.touchDown(at: knife)
        #expect(cut.strokes.count == 2)

        // Far from the end: back to the usual knife above the finger.
        #expect(cut.knifeOffset(forFingerAt: CGPoint(x: 200, y: 40), reach: reach) == CGSize(width: 0, height: -reach))
    }

    @Test func pausingCloseToTheCreaseDoesNotEndTheCut() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 80, y: 200))
        cut.touchMoved(to: CGPoint(x: 20, y: 120))
        cut.touchUp(at: CGPoint(x: 20, y: 120))
        #expect(!cut.isClosed)
    }

    @Test func undoTakesOffTheLastStrokeAndClearEmptiesTheCut() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 80, y: 220))
        cut.touchUp(at: CGPoint(x: 80, y: 220))
        #expect(cut.isPaused)
        cut.touchDown(at: CGPoint(x: 80, y: 220))
        cut.touchMoved(to: CGPoint(x: 0, y: 100))      // crosses the fold: closed
        #expect(cut.isClosed)
        #expect(!cut.isPaused)

        cut.undo()
        #expect(!cut.isClosed)
        #expect(cut.strokes.count == 1)
        #expect(cut.lastPoint == CGPoint(x: 80, y: 220))

        cut.clear()
        #expect(cut.strokes.isEmpty)
        #expect(!cut.isPaused)
    }

    @Test func cutClosesBackOnTheCrease() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 80, y: 200))
        cut.touchMoved(to: CGPoint(x: 10, y: 60))
        cut.touchUp(at: CGPoint(x: 10, y: 60))
        #expect(cut.isClosed)
        #expect(cut.lastPoint == CGPoint(x: 0, y: 60))

        cut.touchDown(at: CGPoint(x: 0, y: 60))      // closed: no more cutting
        #expect(cut.strokes.count == 1)
    }

    @Test func lingeringNearTheCreaseDoesNotClose() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 15, y: 290))
        cut.touchUp(at: CGPoint(x: 15, y: 290))
        #expect(!cut.isClosed)
    }

    // MARK: - Cut to petal

    /// A dense, wobbly cut from the crease at y = 300 out and back to it at y = 70.
    private var wobblyCut: [CGPoint] {
        (0...120).map { step in
            let t = Double(step) / 120
            return CGPoint(x: sin(t * .pi) * 90 + sin(t * 41) * 2, y: 300 - t * 230)
        }
    }

    @Test func cutBecomesANormalizedPetal() throws {
        let points = try #require(CutShape.petalPoints(from: wobblyCut))
        #expect(CutShape.pointCount.contains(points.count))
        #expect(points.first == [0, 0])
        #expect(points.last?.first == 0)
        for point in points {
            #expect(point.count == 2)
            #expect((0...1).contains(point[0]) && (0...1).contains(point[1]))
        }
        // The tallest point reaches 1, and the shape isn't stretched sideways.
        #expect(points.map { $0[1] }.max() == 1)
        let widest = try #require(points.map { $0[0] }.max())
        #expect(abs(widest - 90.0 / 230.0) < 0.03)
    }

    @Test func cutFromTheTipDownGivesTheSamePetal() {
        #expect(CutShape.petalPoints(from: wobblyCut.reversed()) == CutShape.petalPoints(from: wobblyCut))
    }

    @Test func plainCutStillGetsFivePoints() throws {
        let triangle = [CGPoint(x: 0, y: 300), CGPoint(x: 80, y: 200), CGPoint(x: 0, y: 100)]
        let points = try #require(CutShape.petalPoints(from: triangle))
        #expect(points.count == 5)
    }

    @Test func resumedCutRepeatsAreIgnored() throws {
        let cut = [CGPoint(x: 0, y: 300), CGPoint(x: 60, y: 240), CGPoint(x: 60, y: 240),
                   CGPoint(x: 90, y: 150), CGPoint(x: 0, y: 80)]
        let points = try #require(CutShape.petalPoints(from: cut))
        #expect(Set(points).count == points.count)
    }

    @Test func onlyAClosedCutHasPetalPoints() {
        var cut = CutDrawing(size: sheet)
        cut.touchDown(at: CGPoint(x: 0, y: 300))
        cut.touchMoved(to: CGPoint(x: 80, y: 200))
        cut.touchUp(at: CGPoint(x: 80, y: 200))
        #expect(cut.petalPoints == nil)
        cut.touchDown(at: CGPoint(x: 80, y: 200))
        cut.touchMoved(to: CGPoint(x: 0, y: 90))
        #expect(cut.petalPoints?.first == [0, 0])
    }

    private func decodeRows(_ json: String) throws -> [PetalService.PetalRow] {
        try PetalService.decoder.decode([PetalService.PetalRow].self, from: Data(json.utf8))
    }
}
