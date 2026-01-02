# AWS IoT Asset Tracker Demo

The **Asset Tracker Demo** is a cloud native application built using a serverless architecture based on AWS services to showcase [AWS IoT](https://aws.amazon.com/iot/) integrations for geospatial use cases in conjunction with [Amazon Sidewalk](https://www.amazon.com/Amazon-Sidewalk/), [AWS IoT Core](https://aws.amazon.com/iot-core/), [AWS IoT Core Device Location](https://docs.aws.amazon.com/iot/latest/developerguide/location-resolve.html), and [Amazon Location Services](https://aws.amazon.com/location/) to help Solution Architects around the world to make use of it in their demos and workshops.

This application demonstrates how to track assets using Amazon Sidewalk devices that transmit BLE, Wi-Fi, and GNSS location data. The architecture leverages AWS IoT Core's native Device Location capabilities to automatically resolve device positions without requiring custom Lambda functions for payload decoding or defragmentation.

## Architecture Overview

The application uses the following AWS services:

- **AWS IoT Core for LoRaWAN/Sidewalk**: Receives uplink messages from Sidewalk devices
- **AWS IoT Core Device Location**: Natively resolves device locations from BLE, Wi-Fi, and GNSS data
- **AWS IoT Rules Engine**: Routes location data to downstream services
- **AWS Lambda**: Processes location updates and integrates with Amazon Location Service
- **Amazon Location Service**: Manages device tracking and geofencing
- **AWS AppSync**: Provides real-time GraphQL API for the frontend
- **Amazon DynamoDB**: Stores device configurations and event logs
- **Amazon Cognito**: Handles user authentication
- **Amazon CloudFront & S3**: Hosts the web application

### Key Architecture Changes (v2.0)

This version eliminates custom Lambda functions for payload decoding and defragmentation, instead relying on AWS IoT Core Device Location's built-in capabilities:

- **Removed**: Custom `at-decode.py` and `at-defrag.py` Lambda functions
- **Removed**: DynamoDB Stream-based defragmentation processing
- **Added**: Native AWS IoT Core Device Location integration for automatic position resolution
- **Simplified**: IoT Rules directly transform and route location data from the `$aws/iotwireless/events/position_resolved/sidewalk/+/+` topic

The system now automatically handles:
- BLE beacon scanning and resolution
- Wi-Fi access point scanning and resolution (including fragmented payloads)
- GNSS data processing and resolution (including fragmented payloads)

Location data flows directly from AWS IoT Core Device Location to the IoT Rules Engine, which reformats and publishes to the application's tracking topic (`iot/assettracker`). The backend Lambda function then updates Amazon Location Service tracker with the device position, which triggers real-time updates to the frontend via AppSync subscriptions.

## Architecture Diagram

![Asset Tracker Architecture](infra/architecture.png "Asset Tracker Architecture")

## How to install

If you want to build the application, follow this guided workshop: [https://catalog.workshops.aws/sidewalk-asset-tracking/en-US](https://catalog.workshops.aws/sidewalk-asset-tracking/en-US)

**Note**: The workshop may reference the older architecture with custom Lambda functions. For the current implementation:

1. Deploy the backend infrastructure using AWS CDK (see `infra/backend/` directory)
2. Deploy the uplink infrastructure using CloudFormation: `infra/uplinkdecode/template.yml` 
3. Configure your Amazon Sidewalk devices to use AWS IoT Core Device Location for position resolution

The IoT Rule `at_uplink_location` automatically subscribes to AWS IoT Core Device Location events and routes resolved positions to your application.

## Contributions

To contribute with improvements and bug fixes, see [CONTRIBUTING](CONTRIBUTING.md).

## Security
The sample code; software libraries; command line tools; proofs of concept; templates; or other related technology (including any of the foregoing that are provided by our personnel) is provided to you as AWS Content under the AWS Customer Agreement, or the relevant written agreement between you and AWS (whichever applies). You should not use this AWS Content in your production accounts, or on production or other critical data. You are responsible for testing, securing, and optimizing the AWS Content, such as sample code, as appropriate for production grade use based on your specific quality control practices and standards. Deploying AWS Content may incur AWS charges for creating or using AWS chargeable resources, such as running Amazon EC2 instances or using Amazon S3 storage.

See [CONTRIBUTING](CONTRIBUTING.md#security-issue-notifications) for more information.

## License

This library is licensed under the MIT-0 License. See the [LICENSE](LICENSE) file.
