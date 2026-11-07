fn main() {}

struct TreeNode {
    val: u32,
    left: Option<Box<TreeNode>>,
    right: Option<Box<TreeNode>>,
}

impl TreeNode {
    fn new(val: u32) -> Self {
        Self {
            val,
            left: None,
            right: None,
        }
    }
    fn insert(root: &TreeNode, val: u32) {
        if Some(*root) = None {}
    }
}
