# PO Value Update Report - Documentation

## Report: "Update PO Value for Quotes" (ID: 50999)

### Purpose
This report is designed to update older Work Order Details where the Quote is marked as "Accepted" but the PO Value field is not synchronized with the calculated Quote Price. This is useful for data cleanup and migration scenarios.

### Features

#### Safe Operation
- **Test Mode**: Default mode that shows what would be updated without making changes
- **Progress Tracking**: Visual progress indicator during processing
- **Error Handling**: Comprehensive error reporting and rollback protection

#### Filtering Options
- **Date Range**: Filter by Receive Date (start and end dates)
- **Automatic Filtering**: Only processes records where Quote = Accepted
- **Smart Detection**: Only updates records where PO Value differs from calculated Quote Price

#### Calculation Logic
For records where Quote = Accepted:
```
PO Value = Original Parts Price + Original Labor Price + Order Adj.
```

### How to Use

#### Access
1. Navigate to **Sales & Marketing Role Center**
2. Go to **Reporting** section
3. Click **Update PO Value for Quotes**

#### Steps
1. **Set Date Range** (optional):
   - Start Date: Filter records from this Receive Date
   - End Date: Filter records up to this Receive Date
   - Leave blank to include all dates

2. **Choose Mode**:
   - **Test Mode ON**: Preview what would be changed (recommended first run)
   - **Test Mode OFF**: Actually update the records

3. **Run Report**:
   - Click OK to start processing
   - Monitor progress dialog
   - Review completion message

#### Recommended Workflow
1. **First Run**: Use Test Mode to see how many records would be affected
2. **Review Results**: Analyze the proposed changes
3. **Production Run**: Turn off Test Mode and run for actual updates
4. **Verify**: Check a few updated records to confirm correct values

### Security
- **Permission Required**: PO VALUE UPDATE permission set
- **Data Access**: Requires RIMD (Read, Insert, Modify, Delete) on WorkOrderDetail table
- **Access Control**: Protected by permission-based access in Role Center

### Technical Details
- **Object ID**: Report 50999
- **Permission Set**: 50999 "PO VALUE UPDATE"
- **Processing**: Only records with Quote = Accepted
- **Tolerance**: Ignores differences smaller than $0.01 (rounding tolerance)
- **Update Method**: Uses fresh record retrieval to avoid locking issues

### Error Handling
- Individual record errors don't stop processing
- Error count reported at completion
- Failed updates logged with Work Order Number
- Transaction safety with proper record locking

### Performance
- Processes records one at a time for safety
- Progress dialog prevents timeout appearance
- Efficient filtering reduces unnecessary processing
- Memory-efficient design for large datasets

### Maintenance Notes
- Run periodically for historical data cleanup
- Monitor error reports for data quality issues
- Consider running after major quote processing changes
- Test mode recommended before large updates

### Integration
This report complements the existing PO Value synchronization features:
- **WorkOrderDetail.OnValidate("PO Value")**: Real-time validation
- **Status.OnValidate(Status)**: Updates when QOT step completed
- **Work Order Detail Page**: OnQueryClosePage validation
- **Quote Phase 3 Accept()**: Quote acceptance synchronization
- **ReQuote/QuoteModify**: Modified codeunits now include PO Value updates

This ensures comprehensive PO Value synchronization across all quote lifecycle events.