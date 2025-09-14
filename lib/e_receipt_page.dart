// ignore_for_file: use_build_context_synchronously

import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:screenshot/screenshot.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'dart:typed_data';

class EReceiptPage extends StatelessWidget {
  final String orderId;
  final String orderType;
  final String deliveryAddress;
  final DateTime orderDate;
  final String couponCode;
  final double subtotal;
  final double taxes;
  final double deliveryCharge;
  final double discount;
  final double voucherStick;

  // Screenshot controller to capture the widget
  final ScreenshotController _screenshotController = ScreenshotController();

  EReceiptPage({
    super.key,
    required this.orderId,
    required this.orderType,
    required this.deliveryAddress,
    required this.orderDate,
    required this.couponCode,
    required this.subtotal,
    required this.taxes,
    required this.deliveryCharge,
    required this.discount,
    required this.voucherStick,
  });

  // Request storage permission
  Future<bool> _requestStoragePermission() async {
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      status = await Permission.storage.request();
    }
    // For iOS, also check photos permission
    if (Platform.isIOS) {
      status = await Permission.photos.status;
      if (!status.isGranted) {
        status = await Permission.photos.request();
      }
    }
    return status.isGranted;
  }

  Future<void> _saveReceiptAsImage(BuildContext context) async {
    if (await _requestStoragePermission()) {
      final Uint8List? capturedBytes = await _screenshotController.capture();
      if (capturedBytes != null) {
        final decodedImage = img.decodeImage(capturedBytes);
        if (decodedImage != null) {
          // Create a white background
          final whiteBackground = img.Image(
            width: decodedImage.width,
            height: decodedImage.height,
          );

          // Fill with white
          img.fill(whiteBackground, color: img.ColorRgb8(255, 255, 255));

          // Draw the receipt image onto the white background
          img.compositeImage(whiteBackground, decodedImage);

          // Encode as JPG
          final jpgBytes = Uint8List.fromList(
            img.encodeJpg(whiteBackground, quality: 95),
          );

          // Save to gallery
          final result = await SaverGallery.saveImage(
            jpgBytes,
            quality: 95,
            fileName: "e_receipt_$orderId.jpg",
            skipIfExists: false,
            androidRelativePath: "Pictures/AquaFill",
          );

          ScaffoldMessenger.of(context).removeCurrentSnackBar();
          if (result.isSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "E-Receipt saved to gallery as e_receipt_$orderId.jpg",
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.blue,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Failed to save E-Receipt to gallery"),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.blue,
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to capture E-Receipt"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.blue,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Storage or photos permission denied"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          "E-Receipt",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _saveReceiptAsImage(context),
            icon: CircleAvatar(
              backgroundColor: const Color.fromARGB(255, 235, 235, 235),
              child: const Icon(
                Icons.download_rounded,
                color: Colors.black,
                size: 24,
              ),
            ),
            tooltip: "Save as Image",
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),

              // Order Confirmation
              const Center(
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 70,
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  "AquaFill Order Confirmed!",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 32),

              // Order Details
              const Text(
                "Order Details",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const DottedLine(
                dashLength: 6,
                dashGapLength: 4,
                lineThickness: 1,
                dashColor: Color.fromARGB(255, 215, 215, 215),
              ),
              const SizedBox(height: 12),
              _summaryRow("Order ID", orderId),
              _summaryRow("Order Type", orderType),
              _summaryRow("Delivery Address", deliveryAddress),
              _summaryRow("Order Date", "${orderDate.toLocal()}".split(' ')[0]),
              _summaryRow("Coupon Code", couponCode),
              const SizedBox(height: 16),
              const DottedLine(
                dashLength: 6,
                dashGapLength: 4,
                lineThickness: 1,
                dashColor: Color.fromARGB(255, 215, 215, 215),
              ),
              const SizedBox(height: 12),
              // Barcode
              Center(
                child: BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: orderId,
                  width: 200,
                  height: 80,
                  drawText: true,
                ),
              ),
              // Payment Summary
              const SizedBox(height: 12),
              const Text(
                "Payment Summary",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(2),
                ),
                child: _summaryRow(
                  "Subtotal (Items)",
                  "₱${(subtotal + discount + voucherStick - taxes - deliveryCharge).toStringAsFixed(2)}",
                ),
              ),
              const SizedBox(height: 4),
              _summaryRow(
                "Delivery Charge",
                "₱${deliveryCharge.toStringAsFixed(2)}",
              ),
              _summaryRow("Taxes", "₱${taxes.toStringAsFixed(2)}"),
              _summaryRow("Discount", "-₱${discount.toStringAsFixed(2)}"),
              if (voucherStick > 0)
                _summaryRow(
                  "Voucher Stick Used",
                  "-₱${voucherStick.toStringAsFixed(2)}",
                ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(2),
                ),
                child: _summaryRow(
                  "Total",
                  "₱${subtotal.toStringAsFixed(2)}",
                  isBold: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
