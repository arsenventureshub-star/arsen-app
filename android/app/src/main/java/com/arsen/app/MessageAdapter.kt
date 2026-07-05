package com.arsen.app

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.arsen.app.data.Message

class MessageAdapter(private val currentUid: String) : RecyclerView.Adapter<MessageAdapter.VH>() {
    private val items = mutableListOf<Pair<Message, String>>()

    fun addMessage(msg: Message, plainText: String) {
        items.add(Pair(msg, plainText))
        notifyItemInserted(items.size - 1)
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): VH {
        val inflater = LayoutInflater.from(parent.context)
        val view = inflater.inflate(viewType, parent, false)
        return VH(view)
    }

    override fun onBindViewHolder(holder: VH, position: Int) {
        val (msg, text) = items[position]
        holder.bind(msg, text, msg.fromUid == currentUid)
    }

    override fun getItemCount(): Int = items.size

    override fun getItemViewType(position: Int): Int {
        val (msg, _) = items[position]
        return if (msg.fromUid == currentUid) R.layout.item_message_sent else R.layout.item_message_received
    }

    class VH(view: View) : RecyclerView.ViewHolder(view) {
        private val tv = view.findViewById<TextView>(R.id.tv_message)
        fun bind(msg: Message, text: String, isMine: Boolean) {
            tv.text = text
        }
    }
}
