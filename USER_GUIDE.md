# Tax Exempt Certificate Management System - User Guide

## Table of Contents
1. [Overview](#overview)
2. [Getting Started](#getting-started)
3. [Customer-Level Tax Exempt Certificates](#customer-level-tax-exempt-certificates)
4. [Ship-to Address Tax Exempt Certificates](#ship-to-address-tax-exempt-certificates)
5. [Unified Certificate Management](#unified-certificate-management)
6. [Document Management](#document-management)
7. [Certificate Status Management](#certificate-status-management)
8. [Reporting](#reporting)
9. [Best Practices](#best-practices)
10. [Troubleshooting](#troubleshooting)

## Overview

The Tax Exempt Certificate Management System allows you to manage tax exemption certificates for customers at two levels:
- **Customer Level**: Certificates that apply to the entire customer account
- **Ship-to Level**: Certificates that apply only to specific ship-to addresses

### Key Features
- Document upload and management (PDF files)
- Certificate status tracking (Active, Expired, Under Review, etc.)
- Expiration monitoring and alerts
- Unified view of all certificates
- Integration with sales processes

## Getting Started

### Accessing the System

The Tax Exempt Certificate system can be accessed through several entry points:

1. **From Role Centers**:
   - Order Processor Role Center → Actions → Certificates → Tax Exempt Certificates
   - Sales & Marketing Role Center → Actions → Certificates → Tax Exempt Certificates

2. **From Customer Card**:
   - Navigate to any customer card
   - Look for the "Tax Exempt Certificates" section in the factboxes
   - Click on certificate counts or use the "View Certificates" action

3. **From Ship-to Address**:
   - Navigate to a ship-to address card
   - Use the "Ship-to Tax Exempt Certificates" actions

## Customer-Level Tax Exempt Certificates

### Creating a New Customer Certificate

1. **From Customer Card**:
   - Open the customer card
   - In the Tax Exempt Certificates factbox, click "New Customer Certificate"
   - The customer number will be automatically filled

2. **From Certificate List**:
   - Go to Tax Exempt Certificate List
   - Click "New"
   - Enter the customer number first

### Required Fields

- **Certificate No.**: Unique identifier for the certificate
- **Customer No.**: The customer this certificate applies to
- **Issue Date**: When the certificate was issued
- **Expiration Date**: When the certificate expires (optional)
- **Certificate Type**: Type of exemption (Sales Tax, Use Tax, etc.)
- **Exemption Type**: Specific exemption category

### Optional Fields

- **Issuing Authority**: Government agency that issued the certificate
- **Certificate Description**: Additional details about the certificate
- **Internal Notes**: Internal company notes (not visible to customer)

## Ship-to Address Tax Exempt Certificates

### Creating a New Ship-to Certificate

1. **From Ship-to Address Card**:
   - Open the ship-to address card
   - Click "New Ship-to Tax Exempt Cert."
   - Customer No. and Ship-to Code will be automatically filled

2. **From Customer Card**:
   - Open the customer card
   - Click "Ship-to Certificates" in the factbox
   - Click "New" from the list

### Key Differences from Customer Certificates

- **Ship-to Code**: Required field specifying which ship-to address this applies to
- **Scope**: Only applies to transactions shipped to that specific address
- **Priority**: Ship-to certificates take precedence over customer-level certificates

### Ship-to Code Selection

**Important**: You must select a Customer No. first before the Ship-to Code dropdown will show any values.

1. Enter or select the Customer No.
2. The Ship-to Code field becomes editable
3. Click the dropdown to see ship-to addresses for that customer
4. Select the appropriate ship-to address

## Unified Certificate Management

### Unified Certificate List

The Unified Tax Exempt Certificate List provides a single view of all certificates (both customer-level and ship-to level).

**Accessing**: Role Center → Actions → Certificates → "All Tax Exempt Certificates"

### Features

- **Combined View**: See all certificates in one list
- **Customer Filter**: Filter by specific customer to see all their certificates
- **Certificate Type**: Distinguish between "Customer" and "Ship-to" certificates
- **Status Indicators**: Quick visual status of each certificate
- **Document Status**: Shows if a certificate document is attached

### Filtering Options

- **Customer Filter**: Enter customer number to see only their certificates
- **Status Filter**: Filter by certificate status
- **Expiration Filter**: Show only expired or expiring certificates
- **Document Filter**: Show only certificates with or without documents

## Document Management

### Uploading Certificate Documents

1. **From Certificate Card**:
   - Open the certificate card
   - In the Document section, drag and drop a PDF file onto the "Certificate Document" field
   - Or click the field and browse for a file

2. **Supported Formats**:
   - PDF files (recommended)
   - Image files (JPG, PNG)

### Viewing Documents

1. **From Certificate Card**:
   - Click "View Document" action
   - Document will open in your default PDF viewer

2. **From Certificate List**:
   - Select a certificate with a document
   - Click "View Document" action

### Downloading Documents

1. Click "Download Document" action
2. Choose save location
3. File will be saved with the original filename or auto-generated name

### Document Status

- **Has Document**: "Yes" indicates a document is attached
- **Document File Name**: Shows the name of the uploaded file
- **Upload Status**: Confirms successful upload with file details

## Certificate Status Management

### Available Statuses

- **Active**: Certificate is valid and current
- **Expired**: Certificate has passed its expiration date
- **Under Review**: Certificate is being reviewed/verified
- **Rejected**: Certificate has been rejected
- **Suspended**: Certificate is temporarily suspended

### Status Updates

1. **Manual Status Changes**:
   - Open certificate card
   - Change the "Status" field
   - Save the record

2. **Automatic Status Updates**:
   - System automatically marks certificates as "Expired" when expiration date passes
   - Integration with external systems can update statuses

### Expiration Management

- **Expiration Warnings**: System shows warnings for certificates expiring within 30 days
- **Color Coding**: 
  - Red: Expired certificates
  - Yellow: Certificates expiring soon
  - Green: Current certificates

## Reporting

### Available Reports

1. **Tax Exempt Certificate List**:
   - Comprehensive list of all customer certificates
   - Filter by customer, status, or date range

2. **Ship-to Tax Exempt Certificate List**:
   - List of all ship-to specific certificates
   - Shows ship-to address details

3. **Unified Certificate Report**:
   - Combined report of all certificate types
   - Useful for auditing and compliance

### Running Reports

1. From certificate lists, click "Print List" action
2. Set filters as needed
3. Preview or print the report

## Best Practices

### Certificate Entry

1. **Always upload documents**: Attach the actual certificate document for verification
2. **Use consistent naming**: Follow a standard format for certificate numbers
3. **Set expiration dates**: Even if not required, track when certificates expire
4. **Add descriptions**: Use the description field for additional context

### Document Management

1. **PDF format preferred**: PDFs are easier to view and share
2. **Clear scans**: Ensure document scans are legible
3. **Original filenames**: Use descriptive filenames for uploaded documents

### Status Management

1. **Regular reviews**: Periodically review certificate statuses
2. **Proactive renewals**: Contact customers before certificates expire
3. **Documentation**: Keep notes about status changes and reasons

### Customer Communication

1. **Expiration notices**: Alert customers when certificates are expiring
2. **Status updates**: Inform customers of any status changes
3. **Document requests**: Request new documents when needed

## Troubleshooting

### Common Issues

**Q: Ship-to Code dropdown is empty**
A: Make sure you've selected a Customer No. first. The Ship-to Code field only shows addresses for the selected customer.

**Q: Document upload failed**
A: 
- Check file size (should be under 10MB)
- Ensure file is not corrupted
- Try uploading a different file format (PDF recommended)

**Q: Certificate not showing in unified list**
A: 
- Check if filters are applied
- Refresh the page
- Verify the certificate was saved properly

**Q: New certificate doesn't auto-fill customer**
A: This happens when accessing the certificate list directly. Navigate through the customer card or ship-to address to maintain context.

**Q: Cannot edit Ship-to Code field**
A: The Ship-to Code field is only editable when a Customer No. is selected first. This is by design to ensure data integrity.

### Getting Help

1. **Field Tooltips**: Hover over field labels for helpful information
2. **Required Fields**: Red asterisks (*) indicate mandatory fields
3. **Validation Messages**: Pay attention to error messages for guidance
4. **Support**: Contact your system administrator for technical issues

### Data Validation

The system includes several validation rules:
- Certificate numbers must be unique per customer/ship-to combination
- Expiration dates cannot be in the past (warning only)
- Ship-to codes must exist for the selected customer
- Status changes are tracked and logged

---

*This guide covers the basic functionality of the Tax Exempt Certificate Management System. For advanced features or system administration tasks, consult your IT department or system administrator.*
