"
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim is a 2D convolution layer (with fused bias) that runs on the OpenCL backend. It receives/returns flat number sequences like every other Layer -- the window (input channels/rows/columns, kernel, stride, padding) is baked into the instance at construction time, so forward: reshapes its flat input internally and flattens its output back before returning, keeping Node/Model's forward: contract unchanged. Its weights are also a flat sequence (out_channels * in_channels * kernel_rows * kernel_columns, row-major), matching what it needs for its OpenCL buffer -- unlike the Pure counterpart, it has no use for a nested per-kernel-element view. backward: computes 3 gradients: bias_gradient (sum of the output gradient over spatial positions per output channel), weight_gradient (correlation of the forward input with the output gradient, same loop shape as Conv2dForward but accumulating over output positions), and input_gradient (a full/transposed convolution -- for each input position, sum contributions from every output position whose receptive field covered it, inverting Conv2dForward's oy/ox -> iy/ix mapping).
"
Class {
	#name : 'Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim',
	#superclass : 'Object',
	#traits : 'TLayerNeuralNetworkMachineLearningRudesheim + TReleasableRudesheim + TShouldntNewRudesheim',
	#classTraits : 'TLayerNeuralNetworkMachineLearningRudesheim classTrait + TShouldntNewRudesheim classTrait',
	#instVars : [
		'weightsBuffer',
		'biasesBuffer',
		'window',
		'outChannels'
	],
	#category : 'Rudesheim-NeuralNetwork-OpenCL-Private',
	#package : 'Rudesheim-NeuralNetwork-OpenCL-Private'
}

{ #category : 'instance creation' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim class >> fromSoilGraphNodeRecord: aGraphNodeRecordSoilNeuralNetworkMachineLearningRudesheim [
	|
		weightsDescriptor
		biasesDescriptor
	|

	weightsDescriptor :=
		aGraphNodeRecordSoilNeuralNetworkMachineLearningRudesheim tensorDescriptorRecords
			detect:
			[ :each |
				each tensorKindClass = WeightsTensorSoilNeuralNetworkMachineLearningRudesheim.
			].

	biasesDescriptor :=
		aGraphNodeRecordSoilNeuralNetworkMachineLearningRudesheim tensorDescriptorRecords
			detect:
			[ :each |
				each tensorKindClass = BiasesTensorSoilNeuralNetworkMachineLearningRudesheim.
			].

	^ self
		weights:	weightsDescriptor payload
		biases:	biasesDescriptor payload
		window:	aGraphNodeRecordSoilNeuralNetworkMachineLearningRudesheim layerAttributesRecords first.
]

{ #category : 'accessing' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim class >> species [
	^ Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim.
]

{ #category : 'instance creation' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim class >> weights: aWeightsSequenceableCollection
biases: aBiasesSequenceableCollection
window: aWindowSpecificationSoilNeuralNetworkMachineLearningRudesheim [
	^ super new
		setWeights:	aWeightsSequenceableCollection
		biases:	aBiasesSequenceableCollection
		window:	aWindowSpecificationSoilNeuralNetworkMachineLearningRudesheim;
		yourself.
]

{ #category : 'evaluating' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> backward: aTBackwardContextNeuralNetworkMachineLearningRudesheim [
	|
		cl
		queue
		inChannels
		inRows
		inColumns
		outRows
		outColumns
		kernelRows
		kernelColumns
		inputCount
		weightCount
		inputBuffer
		gradientBuffer
		inputGradientBuffer
		biasGradientBuffer
		weightGradientBuffer
		biasGradientKernel
		weightGradientKernel
		inputGradientKernel
	|

	cl := Rudesheim MachineLearning NeuralNetwork OpenCL.
	inChannels := window inputChannels.
	inRows := window input rows.
	inColumns := window input columns.
	outRows := window output rows.
	outColumns := window output columns.
	kernelRows := window kernel rows.
	kernelColumns := window kernel columns.
	inputCount := inChannels * inRows * inColumns.
	weightCount := outChannels * inChannels * kernelRows * kernelColumns.
	queue := cl commandQueue.

	inputBuffer :=
		cl context
			newCLBufferWith:	aTBackwardContextNeuralNetworkMachineLearningRudesheim inputPredictions asArray
			elementType:	TFBasicType float.

	gradientBuffer :=
		cl context
			newCLBufferWith:	aTBackwardContextNeuralNetworkMachineLearningRudesheim gradient asArray
			elementType:	TFBasicType float.

	inputGradientBuffer :=
		cl context
			newCLBufferForElementCount:	inputCount
			elementType:	TFBasicType float.

	biasGradientBuffer :=
		cl context
			newCLBufferForElementCount:	outChannels
			elementType:	TFBasicType float.

	weightGradientBuffer :=
		cl context
			newCLBufferForElementCount:	weightCount
			elementType:	TFBasicType float.

	biasGradientKernel :=
		cl
			kernelAt:	'Conv2dBiasGradient'
			parameterTypes:
			{
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint
			}.

	weightGradientKernel :=
		cl
			kernelAt:	'Conv2dWeightGradient'
			parameterTypes:
			{
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType sint.
				TFBasicType sint
			}.

	inputGradientKernel :=
		cl
			kernelAt:	'Conv2dInputGradient'
			parameterTypes:
			{
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType sint.
				TFBasicType sint
			}.

	^
	[
		queue
			enqueueKernelAndWait:	biasGradientKernel
			forNDRange:
			{
				{
					outChannels
				}
			}
			withArguments:
			{
				gradientBuffer.
				biasGradientBuffer.
				outChannels.
				outRows.
				outColumns
			}.

		queue
			enqueueKernelAndWait:	weightGradientKernel
			forNDRange:
			{
				{
					outChannels.
					inChannels
				}
			}
			withArguments:
			{
				inputBuffer.
				gradientBuffer.
				weightGradientBuffer.
				inChannels.
				inRows.
				inColumns.
				outChannels.
				outRows.
				outColumns.
				kernelRows.
				kernelColumns.
				window stride rows.
				window stride columns.
				window padding top.
				window padding left
			}.

		queue
			enqueueKernelAndWait:	inputGradientKernel
			forNDRange:
			{
				{
					inChannels.
					inRows.
					inColumns
				}
			}
			withArguments:
			{
				weightsBuffer.
				gradientBuffer.
				inputGradientBuffer.
				inChannels.
				inRows.
				inColumns.
				outChannels.
				outRows.
				outColumns.
				kernelRows.
				kernelColumns.
				window stride rows.
				window stride columns.
				window padding top.
				window padding left
			}.

		{
			queue
				readFrom:	inputGradientBuffer
				count:	inputCount
				elementType:	TFBasicType float.
			cl Layer Conv2D
				weights:
				(
					queue
						readFrom:	weightGradientBuffer
						count:	weightCount
						elementType:	TFBasicType float
				)
				biases:
				(
					queue
						readFrom:	biasGradientBuffer
						count:	outChannels
						elementType:	TFBasicType float
				)
				window:	window
		}.
	]
		ensure:
		[
			inputBuffer release.
			gradientBuffer release.
			inputGradientBuffer release.
			biasGradientBuffer release.
			weightGradientBuffer release.
		].
]

{ #category : 'accessing' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> biases [
	^ Rudesheim MachineLearning NeuralNetwork OpenCL commandQueue
		readFrom:	biasesBuffer
		count:	outChannels
		elementType:	TFBasicType float.
]

{ #category : 'evaluating' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> forward: anInputNumbersSequencialCollection [
	|
		cl
		queue
		inputBuffer
		outputBuffer
		kernel
		outputCount
		kernelEvent
	|

	cl := Rudesheim MachineLearning NeuralNetwork OpenCL.
	queue := cl commandQueue.

	inputBuffer :=
		anInputNumbersSequencialCollection
			asOpenCLBufferRudesheim:	cl context.

	outputCount := outChannels * window output rows * window output columns.

	outputBuffer :=
		cl context
			newCLBufferForElementCount:	outputCount
			elementType:	TFBasicType float.

	outputBuffer
		count:	outputCount;
		queue:	queue;
		context:	cl context.

	kernel :=
		cl
			kernelAt:	'Conv2dForward'
			parameterTypes:
			{
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType pointer.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType uint.
				TFBasicType sint.
				TFBasicType sint
			}.

	^
	[
		"Not enqueueKernelAndWait: -- see AddLayerOpenCL>>forward: for the
		in-order-queue rationale and why kernelEvent is only waited on in
		the ensure: block below."
		kernelEvent :=
			queue
				enqueueKernel:	kernel
				forNDRange:
				{
					{
						outChannels.
						window output rows.
						window output columns
					}
				}
				withArguments:
				{
					weightsBuffer.
					biasesBuffer.
					inputBuffer.
					outputBuffer.
					window inputChannels.
					window input rows.
					window input columns.
					outChannels.
					window output rows.
					window output columns.
					window kernel rows.
					window kernel columns.
					window stride rows.
					window stride columns.
					window padding top.
					window padding left
				}.

		"See LinearTransformLayerOpenCL>>forward: for why outputBuffer is
		returned live and inputBuffer's release is conditional."
		outputBuffer.
	]
		ensure:
		[
			"See ReLULayerOpenCL>>forward: for why this waits on kernelEvent
			specifically (not queue finish) before releasing a private
			inputBuffer, and why kernelEvent is released unconditionally
			regardless of which branch runs."
			inputBuffer == anInputNumbersSequencialCollection
				ifFalse:
				[
					kernelEvent wait.
					inputBuffer release.
				].

			kernelEvent release.
		].
]

{ #category : 'releasing' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> releaseRudesheim [
	"See LinearTransformLayerOpenCL>>releaseRudesheim for why this exists."
	weightsBuffer releaseRudesheim.
	biasesBuffer releaseRudesheim.
]

{ #category : 'initialization' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> setWeights: aWeightsSequenceableCollection
biases: aBiasesSequenceableCollection
window: aWindowSpecificationSoilNeuralNetworkMachineLearningRudesheim [
	|
		cl
	|

	cl := Rudesheim MachineLearning NeuralNetwork OpenCL.
	window := aWindowSpecificationSoilNeuralNetworkMachineLearningRudesheim.
	outChannels := aWeightsSequenceableCollection size / ( window inputChannels * window kernel rows * window kernel columns ).

	weightsBuffer :=
		cl context
			newCLBufferWith:	aWeightsSequenceableCollection asArray
			elementType:	TFBasicType float.

	biasesBuffer :=
		cl context
			newCLBufferWith:	aBiasesSequenceableCollection asArray
			elementType:	TFBasicType float.
]

{ #category : 'accessing' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> weights [
	^ Rudesheim MachineLearning NeuralNetwork OpenCL commandQueue
		readFrom:	weightsBuffer
		count:	outChannels * window inputChannels * window kernel rows * window kernel columns
		elementType:	TFBasicType float.
]

{ #category : 'converting' }
Conv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim >> withUpdatedWeightsRows: aConv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim
stepFunction: aTStepFunctionNeuralNetworkMachineLearningRudesheim [
	|
		adjust
	|

	adjust :=
	[ :left :right |
		aTStepFunctionNeuralNetworkMachineLearningRudesheim
			valueFrom:	left
			gradient:	right.
	].

	^ self species
		weights:
		(
			self weights
				with:	aConv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim weights
				collect:	adjust
		)
		biases:
		(
			adjust
				value:	self biases
				value:	aConv2DLayerOpenCLNeuralNetworkMachineLearningRudesheim biases
		)
		window:	window.
]
