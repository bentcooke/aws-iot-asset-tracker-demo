# Migration Guide: AWS IoT Core Device Location Integration

## Overview

This guide explains the migration from custom Lambda-based payload decoding to AWS IoT Core's native Device Location capabilities.

## What Changed

### Removed Components

1. **Lambda Functions**:
   - `at-decode.py` - Previously decoded uplink payloads and invoked `GetPositionEstimate`
   - `at-defrag.py` - Previously reassembled fragmented Wi-Fi and GNSS payloads

2. **Infrastructure**:
   - Lambda function definitions and IAM roles
   - DynamoDB Stream on `at-payloads` table
   - Lambda event source mapping for defragmentation
   - Custom payload decoding logic

### New Components

1. **AWS IoT Core Device Location Integration**:
   - Native position resolution for BLE, Wi-Fi, and GNSS data
   - Automatic handling of fragmented payloads
   - Built-in multilateration and geolocation services

2. **Simplified IoT Rule**:
   - Rule name: `at_uplink_location`
   - Subscribes to: `$aws/iotwireless/events/position_resolved/sidewalk/+/+`
   - Publishes to: `iot/assettracker`
   - Transforms GeoJSON format to application-specific format

## Architecture Comparison

### Previous Architecture (v1.x)

```
Sidewalk Device → IoT Core LoRaWAN → IoT Rule → at-decode Lambda
                                                      ↓
                                                  DynamoDB (at-payloads)
                                                      ↓
                                                  DynamoDB Stream
                                                      ↓
                                                  at-defrag Lambda
                                                      ↓
                                          GetPositionEstimate API
                                                      ↓
                                          Publish to iot/assettracker
```

### New Architecture (v2.0)

```
Sidewalk Device → IoT Core LoRaWAN → Device Location Service
                                              ↓
                                    position_resolved event
                                              ↓
                                         IoT Rule Transform
                                              ↓
                                    Publish to iot/assettracker
```

## Data Flow Changes

### Position Resolved Event Format

AWS IoT Core Device Location publishes events in GeoJSON format:

```json
{
  "type": "Feature",
  "geometry": {
    "type": "Point",
    "coordinates": [longitude, latitude]
  },
  "properties": {
    "horizontalAccuracy": 100.5,
    "timestamp": "2024-01-02T12:34:56.789Z"
  }
}
```

### Application Format

The IoT Rule transforms this to the application's expected format:

```json
{
  "deviceId": "assettracker",
  "timestamp": 1704197696789,
  "latitude": 47.6062,
  "longitude": -122.3321,
  "accuracy": {
    "horizontal": 100.5
  },
  "positionProperties": {
    "batteryLevel": 95
  }
}
```

## Migration Steps

### For Existing Deployments

1. **Backup Current Configuration**:
   ```bash
   aws cloudformation describe-stacks --stack-name AssetTrackerUplinkDecode > backup-stack.json
   aws lambda get-function --function-name UplinkDecode > backup-decode-lambda.json
   aws lambda get-function --function-name UplinkDefrag > backup-defrag-lambda.json
   ```

2. **Configure Sidewalk Destination**:
   - Enable Device Location resolver for your Amazon Sidewalk destination
   - Configure position resolvers (Wi-Fi, BLE, GNSS) as needed

3. **Update CloudFormation Stack**:
   ```bash
   cd infra/uplinkdecode
   ./deploy-at-uplink.sh
   ```

4. **Verify IoT Rule**:
   ```bash
   aws iot get-topic-rule --rule-name at_uplink_location
   ```

5. **Test Location Updates**:
   - Send test data from a Sidewalk device
   - Monitor IoT Core logs and the `iot/assettracker` topic
   - Verify location updates appear in the frontend

### For New Deployments

1. **Deploy Backend Infrastructure**:
   ```bash
   cd infra/backend
   npm install
   npx cdk deploy
   ```

2. **Deploy Uplink Infrastructure**:
   ```bash
   cd ../uplinkdecode
   ./deploy-at-uplink.sh
   ```

3. **Configure Sidewalk Devices**:
   - Set up Amazon Sidewalk destination with Device Location enabled
   - Register devices and configure position resolvers

## Device Configuration

### Sidewalk Destination Settings

Ensure your Amazon Sidewalk destination has:

- **Device Location Resolver**: Enabled
- **Supported Technologies**: 
  - Wi-Fi positioning
  - BLE beacon scanning
  - GNSS (for devices with GPS capability)

### Payload Format

Devices should send location data in supported formats:
- **Wi-Fi**: Access point MAC addresses and RSSI values
- **BLE**: Beacon MAC addresses and RSSI values
- **GNSS**: NAV message format compatible with IoT Core

The Device Location service automatically handles:
- Payload defragmentation (for multi-message payloads)
- Position calculation via geolocation APIs
- Accuracy estimation

## Monitoring and Troubleshooting

### CloudWatch Logs

Monitor the following log groups:
- `/aws/iot/rules/at_uplink_location` - IoT Rule execution logs
- `/aws/lambda/decoderFn` - Backend decoder function logs

### IoT Core Testing

Subscribe to MQTT topics for debugging:
```bash
# Raw position resolved events
aws iot subscribe --topic '$aws/iotwireless/events/position_resolved/sidewalk/#'

# Transformed tracker data
aws iot subscribe --topic 'iot/assettracker'
```

### Common Issues

1. **No location data appearing**:
   - Verify Sidewalk destination has Device Location enabled
   - Check device payload format
   - Review IoT Core error logs

2. **Inaccurate positions**:
   - Ensure sufficient Wi-Fi APs or BLE beacons are visible
   - Check GNSS signal quality
   - Verify timestamp accuracy in payloads

3. **Frontend not updating**:
   - Confirm Location Service tracker is receiving updates
   - Check EventBridge rule configuration
   - Verify AppSync subscriptions are active

## Benefits of Migration

1. **Reduced Complexity**:
   - No custom Lambda code to maintain
   - Automatic payload defragmentation
   - Built-in error handling and retries

2. **Improved Performance**:
   - Lower latency (no Lambda cold starts)
   - Automatic scaling by AWS service
   - Optimized geolocation algorithms

3. **Cost Optimization**:
   - Fewer Lambda invocations
   - No DynamoDB Stream costs
   - Simplified infrastructure

4. **Enhanced Reliability**:
   - AWS-managed service availability
   - Automatic failover and redundancy
   - Reduced custom code surface area

## Rollback Procedure

If you need to rollback to the previous architecture:

1. Restore Lambda functions from backup
2. Redeploy old CloudFormation template
3. Update IoT Rule to invoke Lambda instead of republishing
4. Re-enable DynamoDB Stream on `at-payloads` table

Backup files should be stored in a secure location before migration.

## Support and Resources

- [AWS IoT Core Device Location Documentation](https://docs.aws.amazon.com/iot/latest/developerguide/location-resolve.html)
- [Amazon Sidewalk Developer Guide](https://docs.aws.amazon.com/iot/latest/developerguide/iot-sidewalk.html)
- [AWS IoT Core Rules Engine](https://docs.aws.amazon.com/iot/latest/developerguide/iot-rules.html)

## Version History

- **v2.0** (Current): AWS IoT Core Device Location integration
- **v1.x** (Legacy): Custom Lambda-based decoding and defragmentation
