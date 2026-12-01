//
//  NegativeMergeIndexTests.swift
//  SpreadsheetView
//
//  A merged range whose start column or start row is negative is accepted by
//  reload, then subscripted into the column-width cache, the row-height cache,
//  or the scroll records while a frozen header is laid out. These tests require
//  that range to be left out of the layout map so the sheet still lays out,
//  reports rects, and scrolls. Aborting the process, including with fatalError,
//  does not satisfy them: the host app has to stay up.
//

import XCTest
@testable import SpreadsheetView

final class NegativeMergeIndexTests: XCTestCase {
    private let columnWidths: [CGFloat] = [50, 60, 70, 80]
    private let rowHeights: [CGFloat] = [20, 30, 40, 50]

    func testFrozenColumnHeaderLayoutOmitsNegativeColumnMerge() {
        let bad = CellRange(from: (row: 0, column: -3), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 2, frozenRows: 0, merges: [bad])
        let clean = load(frozenColumns: 2, frozenRows: 0, merges: [])

        sheet.view.layoutSubviews()
        clean.view.layoutSubviews()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testFrozenRowHeaderLayoutOmitsNegativeRowMerge() {
        let bad = CellRange(from: (row: -4, column: 0), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 0, frozenRows: 2, merges: [bad])
        let clean = load(frozenColumns: 0, frozenRows: 2, merges: [])

        sheet.view.layoutSubviews()
        clean.view.layoutSubviews()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testCornerHeaderLayoutOmitsNegativeColumnMerge() {
        let bad = CellRange(from: (row: 0, column: -1), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 2, frozenRows: 2, merges: [bad])
        let clean = load(frozenColumns: 2, frozenRows: 2, merges: [])

        sheet.view.layoutSubviews()
        clean.view.layoutSubviews()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testRectForItemOmitsNegativeColumnMerge() {
        let bad = CellRange(from: (row: 0, column: -1), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 2, frozenRows: 0, merges: [bad])
        let clean = load(frozenColumns: 2, frozenRows: 0, merges: [])
        sheet.view.reloadData()
        clean.view.reloadData()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testRectForItemOmitsNegativeRowMerge() {
        let bad = CellRange(from: (row: -1, column: 0), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 0, frozenRows: 2, merges: [bad])
        let clean = load(frozenColumns: 0, frozenRows: 2, merges: [])
        sheet.view.reloadData()
        clean.view.reloadData()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testScrollToItemOmitsNegativeColumnMerge() {
        let bad = CellRange(from: (row: 0, column: -1), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 2, frozenRows: 0, merges: [bad])
        let clean = load(frozenColumns: 2, frozenRows: 0, merges: [])
        sheet.view.reloadData()
        clean.view.reloadData()

        let indexPath = IndexPath(row: 0, column: 0)
        sheet.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)
        clean.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)

        XCTAssertEqual(sheet.view.contentOffset, clean.view.contentOffset)
        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testScrollToItemOmitsNegativeRowMerge() {
        let bad = CellRange(from: (row: -1, column: 0), to: (row: 0, column: 0))
        let sheet = load(frozenColumns: 0, frozenRows: 2, merges: [bad])
        let clean = load(frozenColumns: 0, frozenRows: 2, merges: [])
        sheet.view.reloadData()
        clean.view.reloadData()

        let indexPath = IndexPath(row: 0, column: 0)
        sheet.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)
        clean.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)

        XCTAssertEqual(sheet.view.contentOffset, clean.view.contentOffset)
        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
    }

    func testValidFrozenMergeRemainsWhenAnotherMergeStartsNegative() {
        let bad = CellRange(from: (row: 0, column: -1), to: (row: 0, column: 0))
        let good = CellRange(from: (row: 1, column: 0), to: (row: 1, column: 1))
        let sheet = load(frozenColumns: 2, frozenRows: 0, merges: [bad, good])
        let clean = load(frozenColumns: 2, frozenRows: 0, merges: [good])

        sheet.view.layoutSubviews()
        clean.view.layoutSubviews()

        assertUnmergedCell(sheet.view, matches: clean.view, row: 0, column: 0)
        assertSameMerge(sheet.view, clean.view, row: 1, column: 0, expected: good)

        let indexPath = IndexPath(row: 1, column: 0)
        sheet.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)
        clean.view.scrollToItem(at: indexPath, at: [.right, .bottom], animated: false)
        XCTAssertEqual(sheet.view.contentOffset, clean.view.contentOffset)
    }

    private func assertUnmergedCell(_ view: SpreadsheetView, matches clean: SpreadsheetView, row: Int, column: Int, file: StaticString = #file, line: UInt = #line) {
        let indexPath = IndexPath(row: row, column: column)
        XCTAssertNil(view.mergedCell(for: Location(row: row, column: column)), file: file, line: line)
        XCTAssertNil(clean.mergedCell(for: Location(row: row, column: column)), file: file, line: line)
        XCTAssertEqual(view.rectForItem(at: indexPath), clean.rectForItem(at: indexPath), file: file, line: line)
        XCTAssertGreaterThan(view.rectForItem(at: indexPath).width, 0, file: file, line: line)
        XCTAssertGreaterThan(view.rectForItem(at: indexPath).height, 0, file: file, line: line)
    }

    private func assertSameMerge(_ view: SpreadsheetView, _ clean: SpreadsheetView, row: Int, column: Int, expected: CellRange, file: StaticString = #file, line: UInt = #line) {
        let indexPath = IndexPath(row: row, column: column)
        let actual = view.mergedCell(for: Location(row: row, column: column))
        let reference = clean.mergedCell(for: Location(row: row, column: column))
        XCTAssertEqual(actual?.from.row, expected.from.row, file: file, line: line)
        XCTAssertEqual(actual?.from.column, expected.from.column, file: file, line: line)
        XCTAssertEqual(actual?.to.row, expected.to.row, file: file, line: line)
        XCTAssertEqual(actual?.to.column, expected.to.column, file: file, line: line)
        XCTAssertEqual(reference?.from.row, expected.from.row, file: file, line: line)
        XCTAssertEqual(reference?.to.column, expected.to.column, file: file, line: line)
        XCTAssertEqual(view.rectForItem(at: indexPath), clean.rectForItem(at: indexPath), file: file, line: line)
    }

    private func load(frozenColumns: Int, frozenRows: Int, merges: [CellRange]) -> (view: SpreadsheetView, data: NegativeMergeSheet) {
        let data = NegativeMergeSheet(columnWidths: columnWidths, rowHeights: rowHeights,
                                      frozenColumns: frozenColumns, frozenRows: frozenRows, merges: merges)
        let view = SpreadsheetView(frame: CGRect(x: 0, y: 0, width: 130, height: 80))
        view.intercellSpacing = CGSize(width: 1, height: 1)
        view.dataSource = data
        return (view, data)
    }
}

private final class NegativeMergeSheet: SpreadsheetViewDataSource {
    let columnWidths: [CGFloat]
    let rowHeights: [CGFloat]
    let frozenColumnCount: Int
    let frozenRowCount: Int
    let merges: [CellRange]

    init(columnWidths: [CGFloat], rowHeights: [CGFloat], frozenColumns: Int, frozenRows: Int, merges: [CellRange]) {
        self.columnWidths = columnWidths
        self.rowHeights = rowHeights
        self.frozenColumnCount = frozenColumns
        self.frozenRowCount = frozenRows
        self.merges = merges
    }

    func numberOfColumns(in spreadsheetView: SpreadsheetView) -> Int { columnWidths.count }
    func numberOfRows(in spreadsheetView: SpreadsheetView) -> Int { rowHeights.count }
    func spreadsheetView(_ spreadsheetView: SpreadsheetView, widthForColumn column: Int) -> CGFloat { columnWidths[column] }
    func spreadsheetView(_ spreadsheetView: SpreadsheetView, heightForRow row: Int) -> CGFloat { rowHeights[row] }
    func spreadsheetView(_ spreadsheetView: SpreadsheetView, cellForItemAt indexPath: IndexPath) -> Cell? { nil }
    func mergedCells(in spreadsheetView: SpreadsheetView) -> [CellRange] { merges }
    func frozenColumns(in spreadsheetView: SpreadsheetView) -> Int { frozenColumnCount }
    func frozenRows(in spreadsheetView: SpreadsheetView) -> Int { frozenRowCount }
}
